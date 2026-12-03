#include "spotify/soloist.h"
#include <QCryptographicHash>
#include <QDir>
#include <QElapsedTimer>
#include <QFile>
#include <QFileInfo>
#include <QRegularExpression>
#include <QSet>
#include <QTimeZone>
#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkReply>
#include <QRandomGenerator>
#include <QStandardPaths>
#include <QSysInfo>
#include <QTemporaryDir>
#include <QTemporaryFile>
#include <QUrl>
#include <signal.h>
#include <sys/prctl.h>

namespace {
const QStringList allowedNames{"soloist", "THIRD_PARTY_LICENSES.txt", "CHANGELOG.md"};
constexpr auto ownerOnly = QFileDevice::ReadOwner | QFileDevice::WriteOwner | QFileDevice::ExeOwner;

void privateDirectory(const QString &path) {
  QDir().mkpath(path);
  QFile::setPermissions(path, ownerOnly);
}

QString runTar(const QStringList &args, QByteArray *output) {
  QProcess tar;
  tar.start("tar", args);
  if (!tar.waitForFinished(30000) || tar.exitStatus() != QProcess::NormalExit || tar.exitCode() != 0)
    return "The Soloist archive could not be read.";
  if (output)
    *output = tar.readAllStandardOutput();
  return {};
}

QByteArray sha256Of(const QString &path) {
  QFile file(path);
  if (!file.open(QIODevice::ReadOnly))
    return {};
  QCryptographicHash hash(QCryptographicHash::Sha256);
  hash.addData(&file);
  return hash.result().toHex();
}
}

Soloist::Soloist(QObject *parent, bool restore) : QObject(parent) {
  m_portTimer.setInterval(250);
  connect(&m_portTimer, &QTimer::timeout, this, &Soloist::waitForPort);
  m_restartTimer.setSingleShot(true);
  connect(&m_restartTimer, &QTimer::timeout, this, &Soloist::launch);
  m_provenTimer.setSingleShot(true);
  m_provenTimer.setInterval(5 * 60 * 1000);
  connect(&m_provenTimer, &QTimer::timeout, this, [this] { m_crashes = 0; });
  connect(&m_socket, &QWebSocket::textMessageReceived, this, [this](const QString &text) {
    const auto event = QJsonDocument::fromJson(text.toUtf8()).object().toVariantMap();
    const auto type = event.value("type").toString();
    if (type == "auth_state") {
      if (event.value("logged_in").toBool()) {
        setState("ready", QString("Ready. Spotify plays on this computer as “%1”.").arg(m_deviceName));
        m_provenTimer.start();
      } else {
        setState("pairing", QString("Open Spotify and choose “%1” in the device list once to finish pairing.").arg(m_deviceName));
      }
    }
    emit message(event);
  });
  connect(&m_socket, &QWebSocket::connected, this, &Soloist::connectedChanged);
  connect(&m_socket, &QWebSocket::disconnected, this, [this] {
    emit connectedChanged();
    if (m_process && !m_stopping)
      m_process->terminate();
  });
  if (restore && enabled() && installed() && keySaved())
    QTimer::singleShot(0, this, &Soloist::start);
}

Soloist::~Soloist() {
  m_stopping = true;
  m_portTimer.stop();
  if (m_process) {
    m_process->disconnect(this);
    m_process->kill();
    m_process->waitForFinished(1000);
  }
  for (auto *reply : m_network.findChildren<QNetworkReply *>()) {
    reply->disconnect(this);
    reply->abort();
  }
}

QString Soloist::artifactFor(const QString &architecture) {
  if (architecture == "x86_64")
    return "soloist_release_x86_64.tar.gz";
  if (architecture == "arm64")
    return "soloist_release_arm64.tar.gz";
  if (architecture == "arm")
    return "soloist_release_arm32.tar.gz";
  return {};
}

bool Soloist::validKey(const QString &key) {
  return !key.isEmpty() && key.size() <= 4096 && !key.contains(QRegularExpression("\\s"));
}

bool Soloist::acceptableArchive(const QStringList &names, const QStringList &verbose) {
  if (names.isEmpty() || names.size() > allowedNames.size() || verbose.size() != names.size())
    return false;
  QSet<QString> seen;
  for (const auto &name : names) {
    if (!allowedNames.contains(name) || seen.contains(name))
      return false;
    seen.insert(name);
  }
  for (const auto &line : verbose)
    if (!line.startsWith('-'))
      return false;
  return seen.contains("soloist");
}

QString Soloist::deviceNameFor(const QString &instance, const QString &dataPath) {
  const auto digest = QCryptographicHash::hash((instance + ":" + dataPath).toUtf8(), QCryptographicHash::Sha256).toHex();
  return QString("Kanade (%1)").arg(QString::fromLatin1(digest.left(8)));
}

int Soloist::restartDelayMs(int crashes) {
  static const int delays[]{2000, 10000, 30000};
  return delays[qBound(0, crashes, 2)];
}

QString Soloist::root() const {
  return QStandardPaths::writableLocation(QStandardPaths::AppDataLocation) + "/soloist";
}

QString Soloist::currentDigest() const {
  QFile file(root() + "/current");
  if (!file.open(QIODevice::ReadOnly))
    return {};
  const auto digest = QString::fromUtf8(file.readLine()).trimmed();
  static const QRegularExpression hex("^[0-9a-f]{64}$");
  if (!hex.match(digest).hasMatch() || !QFile::exists(root() + "/builds/" + digest + "/soloist"))
    return {};
  return digest;
}

QDateTime Soloist::installedAt() const {
  QFile file(root() + "/current");
  if (!file.open(QIODevice::ReadOnly))
    return {};
  file.readLine();
  return QDateTime::fromSecsSinceEpoch(file.readLine().trimmed().toLongLong(), QTimeZone::UTC);
}

QString Soloist::executable() const {
  const auto digest = currentDigest();
  return digest.isEmpty() ? QString() : root() + "/builds/" + digest + "/soloist";
}

QString Soloist::instanceId() {
  const auto path = root() + "/instance-id";
  QFile file(path);
  if (file.open(QIODevice::ReadOnly)) {
    const auto id = QString::fromUtf8(file.readAll()).trimmed();
    if (id.size() == 32)
      return id;
  }
  privateDirectory(root());
  QByteArray raw(16, 0);
  QRandomGenerator::system()->fillRange(reinterpret_cast<quint32 *>(raw.data()), 4);
  const auto id = QString::fromLatin1(raw.toHex());
  QFile out(path);
  if (out.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
    out.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    out.write(id.toUtf8());
  }
  return id;
}

void Soloist::setState(const QString &state, const QString &status) {
  m_state = state;
  m_status = status;
  emit changed();
}

void Soloist::setup(const QString &key) {
  const auto trimmed = key.trimmed();
  if (busy())
    return;
  if (!validKey(trimmed)) {
    setState("off", "Paste the Soloist key from developer.spotify.com/dashboard/soloist.");
    return;
  }
  if (artifactFor(QSysInfo::currentCpuArchitecture()).isEmpty()) {
    setState("off", "Spotify does not publish Soloist for this processor.");
    return;
  }
  m_progress = 0;
  auto afterInstall = [this, trimmed](const QString &error) {
    if (!error.isEmpty()) {
      setState("off", error);
      return;
    }
    setState("installing", "Saving the key…");
    saveKey(trimmed, [this](const QString &saveError) {
      if (!saveError.isEmpty()) {
        setState("off", saveError);
        return;
      }
      m_settings.setValue("spotify/soloist/keySaved", true);
      start();
    });
  };
  if (installed()) {
    afterInstall({});
    return;
  }
  setState("installing", "Downloading Soloist…");
  install(afterInstall);
}

void Soloist::install(std::function<void(const QString &)> done) {
  const auto file = artifactFor(QSysInfo::currentCpuArchitecture());
  if (file.isEmpty()) {
    done("Spotify does not publish Soloist for this processor.");
    return;
  }
  privateDirectory(root());
  privateDirectory(root() + "/builds");
  auto *archive = new QTemporaryFile(root() + "/download-XXXXXX.tar.gz", this);
  if (!archive->open()) {
    archive->deleteLater();
    done("Could not write the download.");
    return;
  }
  QNetworkRequest request{QUrl(QString("https://%1/%2").arg(cdnHost, file))};
  request.setTransferTimeout(downloadTimeoutMs);
  request.setAttribute(QNetworkRequest::RedirectPolicyAttribute, QNetworkRequest::NoLessSafeRedirectPolicy);
  auto *reply = m_network.get(request);
  connect(reply, &QNetworkReply::readyRead, this, [reply, archive] {
    archive->write(reply->readAll());
    if (archive->size() > archiveLimit)
      reply->abort();
  });
  connect(reply, &QNetworkReply::downloadProgress, this, [this](qint64 received, qint64 total) {
    m_progress = total > 0 ? qMin(1.0, double(received) / double(total)) : 0;
    emit changed();
  });
  connect(reply, &QNetworkReply::finished, this, [this, reply, archive, done] {
    reply->deleteLater();
    archive->write(reply->readAll());
    archive->flush();
    QString error;
    if (archive->size() > archiveLimit)
      error = "The Soloist download was larger than expected.";
    else if (reply->error() != QNetworkReply::NoError)
      error = "Could not download Soloist.";
    else if (reply->url().scheme() != "https" || reply->url().host() != cdnHost)
      error = "Soloist was offered from an unexpected address.";
    QString digest;
    if (error.isEmpty())
      error = extract(archive->fileName(), &digest);
    archive->deleteLater();
    if (error.isEmpty()) {
      QFile current(root() + "/current");
      if (current.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
        current.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
        current.write((digest + "\n" + QString::number(QDateTime::currentSecsSinceEpoch()) + "\n").toUtf8());
      }
    }
    m_progress = error.isEmpty() ? 1 : 0;
    done(error);
  });
}

QString Soloist::extract(const QString &archive, QString *digest) {
  QByteArray names, verbose;
  if (auto error = runTar({"-tzf", archive}, &names); !error.isEmpty())
    return error;
  if (auto error = runTar({"-tvzf", archive}, &verbose); !error.isEmpty())
    return error;
  const auto nameList = QString::fromUtf8(names).split('\n', Qt::SkipEmptyParts);
  const auto verboseList = QString::fromUtf8(verbose).split('\n', Qt::SkipEmptyParts);
  if (!acceptableArchive(nameList, verboseList))
    return "The Soloist archive was not what was expected.";
  QTemporaryDir staging(root() + "/builds/staging-XXXXXX");
  if (!staging.isValid())
    return "Could not prepare the install folder.";
  QFile::setPermissions(staging.path(), ownerOnly);
  QStringList args{"-xzf", archive, "-C", staging.path(), "--no-same-owner", "--no-same-permissions", "--"};
  args += nameList;
  if (auto error = runTar(args, nullptr); !error.isEmpty())
    return error;
  const auto exe = staging.path() + "/soloist";
  const QFileInfo info(exe);
  if (!info.isFile() || info.isSymLink() || info.size() <= 0 || info.size() > expandedLimit)
    return "The Soloist program was not what was expected.";
  QFile::setPermissions(exe, ownerOnly);
  const auto hash = QString::fromLatin1(sha256Of(exe));
  if (hash.isEmpty())
    return "Could not check the Soloist program.";
  const auto target = root() + "/builds/" + hash;
  if (QDir(target).exists()) {
    if (QString::fromLatin1(sha256Of(target + "/soloist")) != hash)
      return "The installed Soloist failed its integrity check. Remove it and try again.";
  } else {
    staging.setAutoRemove(false);
    if (!QDir().rename(staging.path(), target)) {
      staging.setAutoRemove(true);
      return "Could not install Soloist.";
    }
  }
  *digest = hash;
  return {};
}

void Soloist::saveKey(const QString &key, std::function<void(const QString &)> done) {
  privateDirectory(dataDir());
  auto *process = new QProcess(this);
  auto *timer = new QTimer(process);
  timer->setSingleShot(true);
  connect(timer, &QTimer::timeout, process, &QProcess::kill);
  connect(process, qOverload<int, QProcess::ExitStatus>(&QProcess::finished), this,
          [process, done](int code, QProcess::ExitStatus status) {
            process->deleteLater();
            done(code == 0 && status == QProcess::NormalExit ? QString() : "Soloist did not accept that key.");
          });
  connect(process, &QProcess::errorOccurred, this, [process, done](QProcess::ProcessError error) {
    if (error == QProcess::FailedToStart) {
      process->deleteLater();
      done("Soloist could not be started.");
    }
  });
  process->setProcessChannelMode(QProcess::MergedChannels);
  process->start(executable(), {"setup-api-key", "--data-dir", dataDir()});
  process->write(key.toUtf8() + "\n");
  process->closeWriteChannel();
  timer->start(15000);
}

void Soloist::start() {
  if (m_process || busy())
    return;
  if (!installed() || !keySaved()) {
    setState("off", "Paste the Soloist key first.");
    return;
  }
  m_settings.setValue("spotify/soloist/enabled", true);
  m_stopping = false;
  m_crashes = 0;
  m_expiredRetries = 0;
  const auto age = installedAt();
  if (age.isValid() && age.daysTo(QDateTime::currentDateTimeUtc()) >= refreshAfterDays) {
    setState("installing", "Updating Soloist before it expires…");
    install([this](const QString &) { launch(); });
    return;
  }
  launch();
}

void Soloist::launch() {
  if (m_process || m_stopping)
    return;
  const auto exe = executable();
  if (exe.isEmpty()) {
    setState("off", "Soloist is not installed.");
    return;
  }
  m_deviceName = deviceNameFor(instanceId(), dataDir());
  privateDirectory(dataDir());
  privateDirectory(root() + "/cache");
  QFile::remove(dataDir() + "/ws.addr");
  QFile::remove(dataDir() + "/ws.port");
  m_process = new QProcess(this);
  m_process->setProcessChannelMode(QProcess::MergedChannels);
  m_process->setChildProcessModifier([] { ::prctl(PR_SET_PDEATHSIG, SIGKILL); });
  connect(m_process, &QProcess::readyRead, this, [this] { logOutput(m_process->readAll()); });
  connect(m_process, qOverload<int, QProcess::ExitStatus>(&QProcess::finished), this, &Soloist::onExit);
  connect(m_process, &QProcess::errorOccurred, this, [this](QProcess::ProcessError error) {
    if (error == QProcess::FailedToStart)
      onExit(-1, QProcess::CrashExit);
  });
  m_process->start(exe, {"--device-name", m_deviceName, "--ws", "127.0.0.1:0", "--data-dir", dataDir(),
                         "--cache-dir", root() + "/cache", "--cache-size", "512"});
  setState("starting", "Starting Soloist…");
  m_portWaited.start();
  m_portTimer.start();
}

void Soloist::waitForPort() {
  if (!m_process) {
    m_portTimer.stop();
    return;
  }
  QFile portFile(dataDir() + "/ws.port"), addrFile(dataDir() + "/ws.addr");
  if (portFile.open(QIODevice::ReadOnly) && addrFile.open(QIODevice::ReadOnly)) {
    const auto port = portFile.readAll().trimmed().toUShort();
    if (port > 0 && addrFile.readAll().trimmed() == "127.0.0.1") {
      m_portTimer.stop();
      connectSocket(port);
      return;
    }
  }
  if (m_portWaited.elapsed() > portWaitMs) {
    m_portTimer.stop();
    setState("error", "Soloist did not finish starting.");
    m_process->kill();
  }
}

void Soloist::connectSocket(quint16 port) {
  m_port = port;
  m_socket.open(QUrl(QString("ws://127.0.0.1:%1").arg(port)));
}

void Soloist::onExit(int code, QProcess::ExitStatus) {
  m_portTimer.stop();
  m_provenTimer.stop();
  if (m_socket.state() != QAbstractSocket::UnconnectedState)
    m_socket.close();
  m_port = 0;
  if (m_process) {
    m_process->deleteLater();
    m_process = nullptr;
  }
  if (m_stopping) {
    setState("off", "Soloist is stopped.");
    return;
  }
  const bool expired = code == expiredExitCode || m_logTail.contains("client expired");
  if (expired && m_expiredRetries++ < 1) {
    setState("installing", "This Soloist build expired. Downloading a new one…");
    install([this](const QString &error) {
      if (!error.isEmpty()) {
        setState("error", error);
        return;
      }
      launch();
    });
    return;
  }
  if (m_crashes < 3) {
    const auto delay = restartDelayMs(m_crashes++);
    setState("starting", "Soloist stopped. Restarting…");
    m_restartTimer.start(delay);
    return;
  }
  setState("error", expired ? "Soloist keeps reporting that it has expired."
                            : "Soloist keeps stopping. Its log is output.log in the Soloist folder.");
}

void Soloist::stop() {
  m_stopping = true;
  m_settings.setValue("spotify/soloist/enabled", false);
  m_restartTimer.stop();
  m_portTimer.stop();
  if (!m_process) {
    setState("off", "Soloist is stopped.");
    return;
  }
  m_process->terminate();
  QTimer::singleShot(3000, m_process, &QProcess::kill);
}

void Soloist::logOutput(const QByteArray &bytes) {
  m_logTail = (m_logTail + bytes).right(4096);
  QFile log(root() + "/output.log");
  if (log.size() > logLimit)
    log.remove();
  if (log.open(QIODevice::WriteOnly | QIODevice::Append)) {
    log.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    log.write(bytes);
  }
}
