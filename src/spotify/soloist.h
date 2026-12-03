#pragma once
#include <QDateTime>
#include <QElapsedTimer>
#include <QNetworkAccessManager>
#include <QObject>
#include <QProcess>
#include <QSettings>
#include <QTimer>
#include <QWebSocket>
#include <functional>

class Soloist : public QObject {
  Q_OBJECT
  Q_PROPERTY(QString state READ state NOTIFY changed)
  Q_PROPERTY(QString status READ status NOTIFY changed)
  Q_PROPERTY(double progress READ progress NOTIFY changed)
  Q_PROPERTY(bool installed READ installed NOTIFY changed)
  Q_PROPERTY(bool enabled READ enabled NOTIFY changed)
  Q_PROPERTY(bool keySaved READ keySaved NOTIFY changed)
  Q_PROPERTY(bool busy READ busy NOTIFY changed)
  Q_PROPERTY(QString deviceName READ deviceName NOTIFY changed)
public:
  static constexpr const char *cdnHost = "soloist-builds.spotifycdn.com";
  static constexpr qint64 archiveLimit = 80ll * 1024 * 1024;
  static constexpr qint64 expandedLimit = 160ll * 1024 * 1024;
  static constexpr int downloadTimeoutMs = 180000;
  static constexpr int portWaitMs = 20000;
  static constexpr int expiredExitCode = 10;
  static constexpr int refreshAfterDays = 45;
  static constexpr qint64 logLimit = 1024 * 1024;

  explicit Soloist(QObject *parent = nullptr, bool restore = true);
  ~Soloist() override;

  static QString artifactFor(const QString &architecture);
  static bool validKey(const QString &key);
  static bool acceptableArchive(const QStringList &names, const QStringList &verbose);
  static QString deviceNameFor(const QString &instance, const QString &dataPath);
  static int restartDelayMs(int crashes);

  QString state() const { return m_state; }
  QString status() const { return m_status; }
  double progress() const { return m_progress; }
  bool installed() const { return !currentDigest().isEmpty(); }
  bool enabled() const { return m_settings.value("spotify/soloist/enabled", false).toBool(); }
  bool keySaved() const { return m_settings.value("spotify/soloist/keySaved", false).toBool(); }
  bool busy() const { return m_state == "installing" || m_state == "starting"; }
  QString deviceName() const { return m_deviceName; }
  quint16 port() const { return m_port; }
  QWebSocket *socket() { return &m_socket; }

  Q_INVOKABLE void setup(const QString &key);
  Q_INVOKABLE void start();
  Q_INVOKABLE void stop();

signals:
  void changed();
  void message(const QVariantMap &event);
  void connectedChanged();

private:
  QString root() const;
  QString dataDir() const { return root() + "/data"; }
  QString currentDigest() const;
  QDateTime installedAt() const;
  QString executable() const;
  QString instanceId();
  void setState(const QString &state, const QString &status);
  void install(std::function<void(const QString &error)> done);
  QString extract(const QString &archive, QString *digest);
  void saveKey(const QString &key, std::function<void(const QString &error)> done);
  void launch();
  void waitForPort();
  void connectSocket(quint16 port);
  void onExit(int code, QProcess::ExitStatus status);
  void logOutput(const QByteArray &bytes);

  QSettings m_settings;
  QNetworkAccessManager m_network;
  QProcess *m_process = nullptr;
  QWebSocket m_socket;
  QTimer m_portTimer, m_restartTimer, m_provenTimer;
  QString m_state = "off", m_status, m_deviceName;
  double m_progress = 0;
  quint16 m_port = 0;
  QElapsedTimer m_portWaited;
  int m_crashes = 0;
  int m_expiredRetries = 0;
  bool m_stopping = false;
  QByteArray m_logTail;
};
