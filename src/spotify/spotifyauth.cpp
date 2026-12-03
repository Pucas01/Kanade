#include "spotify/spotifyauth.h"
#include "core/keyring.h"
#include <QClipboard>
#include <QCryptographicHash>
#include <QGuiApplication>
#include <QDesktopServices>
#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QRandomGenerator>
#include <QRegularExpression>
#include <QTcpSocket>
#include <QUrlQuery>

namespace {
const QStringList keyringAttributes{"application", "sung", "account", "spotify"};
QStringList lookupArgs() { return QStringList{"lookup"} + keyringAttributes; }
QStringList storeArgs() { return QStringList{"store", "--label=Kanade Spotify sign-in"} + keyringAttributes; }
QStringList clearArgs() { return QStringList{"clear"} + keyringAttributes; }

const char *const pageStyle = "body{font-family:sans-serif;margin:3em;color:#222}";

QByteArray page(int code, const QString &reason, const QString &message) {
  const QByteArray body = QString("<!doctype html><meta charset=utf-8><title>Kanade</title><style>%1</style><p>%2")
                              .arg(pageStyle, message.toHtmlEscaped()).toUtf8();
  return QString("HTTP/1.1 %1 %2\r\nContent-Type: text/html; charset=utf-8\r\nConnection: close\r\nContent-Length: %3\r\n\r\n")
             .arg(code).arg(reason).arg(body.size()).toUtf8() + body;
}
}

SpotifyAuth::SpotifyAuth(QObject *parent, bool restore) : QObject(parent) {
  m_loginTimeout.setSingleShot(true);
  m_loginTimeout.setInterval(loginTimeoutMs);
  connect(&m_loginTimeout, &QTimer::timeout, this, [this] { finishLogin({}, "Sign-in timed out. Try again."); });
  connect(&m_listener, &QTcpServer::newConnection, this, &SpotifyAuth::onConnection);
  if (!restore || !keyringAvailable())
    return;
  Keyring::run(this, lookupArgs(), {}, [this](bool ok, QByteArray token) {
    const auto saved = QString::fromUtf8(token).trimmed();
    if (!ok || saved.isEmpty())
      return;
    m_refreshToken = saved;
    refresh([this](bool refreshed) {
      if (refreshed)
        loadAccount([](bool) {});
    });
  });
}

SpotifyAuth::~SpotifyAuth() {
  for (auto *reply : m_network.findChildren<QNetworkReply *>()) {
    reply->disconnect(this);
    reply->abort();
  }
}

bool SpotifyAuth::keyringAvailable() const { return Keyring::available(); }

QStringList SpotifyAuth::scopes() {
  return {"user-read-private",         "user-library-read",         "user-library-modify",
          "playlist-read-private",     "playlist-read-collaborative", "user-follow-read",
          "user-read-recently-played", "user-read-playback-state",  "user-modify-playback-state"};
}

bool SpotifyAuth::validClientId(const QString &id) {
  static const QRegularExpression pattern("^[0-9a-f]{32}$");
  return pattern.match(id).hasMatch();
}

QByteArray SpotifyAuth::randomToken(int bytes) {
  QByteArray raw(bytes, 0);
  QRandomGenerator::system()->fillRange(reinterpret_cast<quint32 *>(raw.data()), bytes / 4);
  for (int i = bytes - bytes % 4; i < bytes; ++i)
    raw[i] = char(QRandomGenerator::system()->bounded(256));
  return raw.toBase64(QByteArray::Base64UrlEncoding | QByteArray::OmitTrailingEquals);
}

QByteArray SpotifyAuth::challengeFor(const QByteArray &verifier) {
  return QCryptographicHash::hash(verifier, QCryptographicHash::Sha256)
      .toBase64(QByteArray::Base64UrlEncoding | QByteArray::OmitTrailingEquals);
}

QString SpotifyAuth::parseRedirect(const QByteArray &requestLine, const QByteArray &expectedState, QString *error) {
  const auto parts = requestLine.trimmed().split(' ');
  if (parts.size() < 2 || parts[0] != "GET") {
    *error = "not a redirect";
    return {};
  }
  const QUrl url(QString("http://127.0.0.1") + QString::fromUtf8(parts[1]));
  if (url.path() != "/login") {
    *error = "not a redirect";
    return {};
  }
  const QUrlQuery query(url);
  if (query.hasQueryItem("error")) {
    *error = query.queryItemValue("error") == "access_denied" ? "Spotify access was declined." : "Spotify refused the sign-in.";
    return {};
  }
  if (query.queryItemValue("state").toUtf8() != expectedState) {
    *error = "Spotify sign-in could not be verified. Try again.";
    return {};
  }
  const auto code = query.queryItemValue("code");
  if (code.isEmpty())
    *error = "Spotify sent no sign-in code.";
  return code;
}

void SpotifyAuth::setStatus(const QString &text) {
  m_status = text;
  emit changed();
}

void SpotifyAuth::setClientId(const QString &id) {
  const auto trimmed = id.trimmed().toLower();
  if (trimmed == clientId())
    return;
  if (!trimmed.isEmpty() && !validClientId(trimmed)) {
    setStatus("A Client ID is 32 letters and digits, from your app on the Spotify dashboard.");
    return;
  }
  if (signedIn())
    signOut();
  m_settings.setValue("spotify/clientId", trimmed);
  setStatus({});
}

void SpotifyAuth::signIn() {
  if (m_busy)
    return;
  if (!validClientId(clientId())) {
    setStatus("Enter the Client ID of your Spotify app first.");
    return;
  }
  if (!keyringAvailable()) {
    setStatus("A system keyring is needed to store the sign-in.");
    return;
  }
  if (!m_listener.listen(QHostAddress::LocalHost, redirectPort)) {
    setStatus(QString("Port %1 is in use. Close what is using it and try again.").arg(redirectPort));
    return;
  }
  m_verifier = randomToken(48);
  m_state = randomToken(18);
  QUrlQuery query;
  query.addQueryItem("client_id", clientId());
  query.addQueryItem("response_type", "code");
  query.addQueryItem("redirect_uri", redirectUri());
  query.addQueryItem("code_challenge_method", "S256");
  query.addQueryItem("code_challenge", QString::fromLatin1(challengeFor(m_verifier)));
  query.addQueryItem("state", QString::fromLatin1(m_state));
  query.addQueryItem("scope", scopes().join(' '));
  QUrl url(authorizeUrl());
  url.setQuery(query);
  m_busy = true;
  m_loginTimeout.start();
  setStatus("Approve Kanade in your browser…");
  if (!QDesktopServices::openUrl(url))
    finishLogin({}, "Could not open your browser.");
}

void SpotifyAuth::stopListening() {
  m_loginTimeout.stop();
  if (m_listener.isListening())
    m_listener.close();
}

void SpotifyAuth::cancel() {
  if (!m_busy)
    return;
  stopListening();
  m_busy = false;
  setStatus("Sign-in cancelled.");
}

void SpotifyAuth::copyRedirectUri() {
  QGuiApplication::clipboard()->setText(redirectUri());
  setStatus("Redirect URI copied.");
}

void SpotifyAuth::onConnection() {
  while (auto *socket = m_listener.nextPendingConnection()) {
    auto *buffer = new QByteArray;
    auto *timer = new QTimer(socket);
    timer->setSingleShot(true);
    connect(socket, &QObject::destroyed, [buffer] { delete buffer; });
    connect(timer, &QTimer::timeout, socket, &QTcpSocket::abort);
    connect(socket, &QTcpSocket::disconnected, socket, &QObject::deleteLater);
    connect(socket, &QTcpSocket::readyRead, this, [this, socket, buffer] {
      buffer->append(socket->readAll());
      const auto end = buffer->indexOf("\r\n");
      if (end < 0) {
        if (buffer->size() > requestLineLimit)
          socket->abort();
        return;
      }
      if (end > requestLineLimit) {
        socket->abort();
        return;
      }
      QString error;
      const auto code = parseRedirect(buffer->left(end), m_state, &error);
      if (error == "not a redirect") {
        socket->write(page(400, "Bad Request", "Not a Spotify sign-in redirect."));
        socket->disconnectFromHost();
        return;
      }
      socket->write(error.isEmpty() ? page(200, "OK", "Kanade is signed in to Spotify. You can close this tab.")
                                    : page(400, "Bad Request", error));
      socket->disconnectFromHost();
      finishLogin(code, error);
    });
    timer->start(requestTimeoutMs);
  }
}

void SpotifyAuth::finishLogin(const QString &code, const QString &error) {
  stopListening();
  if (!error.isEmpty() || code.isEmpty()) {
    m_busy = false;
    setStatus(error.isEmpty() ? "Spotify sign-in failed." : error);
    return;
  }
  setStatus("Signing in…");
  exchange(code);
}

void SpotifyAuth::post(const QByteArray &body, std::function<void(const Reply &)> done) {
  QNetworkRequest request{QUrl(tokenUrl())};
  request.setHeader(QNetworkRequest::ContentTypeHeader, "application/x-www-form-urlencoded");
  request.setTransferTimeout(20000);
  auto *reply = m_network.post(request, body);
  connect(reply, &QNetworkReply::finished, this, [reply, done] {
    reply->deleteLater();
    Reply result;
    result.httpStatus = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
    result.body = QJsonDocument::fromJson(reply->readAll()).object().toVariantMap();
    result.ok = reply->error() == QNetworkReply::NoError;
    done(result);
  });
}

QString SpotifyAuth::messageFor(const Reply &reply) const {
  if (reply.httpStatus == 0)
    return "Could not reach Spotify.";
  const auto code = reply.body.value("error").toString();
  if (code == "invalid_client")
    return "Spotify does not recognise that Client ID.";
  if (code == "invalid_grant")
    return "The Spotify sign-in expired. Sign in again.";
  if (code == "invalid_scope")
    return "Spotify refused the requested permissions.";
  return "Spotify refused the sign-in.";
}

void SpotifyAuth::exchange(const QString &code) {
  QUrlQuery form;
  form.addQueryItem("client_id", clientId());
  form.addQueryItem("grant_type", "authorization_code");
  form.addQueryItem("code", code);
  form.addQueryItem("redirect_uri", redirectUri());
  form.addQueryItem("code_verifier", QString::fromLatin1(m_verifier));
  post(form.toString(QUrl::FullyEncoded).toUtf8(), [this](const Reply &reply) {
    m_verifier.clear();
    if (!reply.ok || reply.body.value("access_token").toString().isEmpty()) {
      m_busy = false;
      setStatus(messageFor(reply));
      return;
    }
    adopt(reply.body, false);
    loadAccount([this](bool ok) {
      m_busy = false;
      if (!ok) {
        forget();
        setStatus("Signed in, but Spotify would not say who you are.");
        return;
      }
      Keyring::run(this, storeArgs(), m_refreshToken.toUtf8(), [this](bool stored, QByteArray) {
        setStatus(stored ? QString("Signed in as %1").arg(m_account)
                         : "Signed in, but the sign-in could not be stored for next time.");
      });
    });
  });
}

void SpotifyAuth::storeRefreshToken() {
  if (!keyringAvailable())
    return;
  Keyring::run(this, storeArgs(), m_refreshToken.toUtf8(), [this](bool stored, QByteArray) {
    if (!stored)
      setStatus("The Spotify sign-in could not be stored for next time.");
  });
}

void SpotifyAuth::adopt(const QVariantMap &body, bool persist) {
  m_accessToken = body.value("access_token").toString();
  const auto fresh = body.value("refresh_token").toString();
  if (!fresh.isEmpty() && fresh != m_refreshToken) {
    m_refreshToken = fresh;
    if (persist)
      storeRefreshToken();
  }
  const int lifetime = body.value("expires_in").toInt();
  m_expiresAt = QDateTime::currentDateTimeUtc().addSecs(lifetime > 0 ? lifetime : 3600);
}

void SpotifyAuth::refresh(std::function<void(bool)> done) {
  m_waiting.append(done);
  if (m_refreshing)
    return;
  m_refreshing = true;
  QUrlQuery form;
  form.addQueryItem("client_id", clientId());
  form.addQueryItem("grant_type", "refresh_token");
  form.addQueryItem("refresh_token", m_refreshToken);
  post(form.toString(QUrl::FullyEncoded).toUtf8(), [this](const Reply &reply) {
    m_refreshing = false;
    const bool ok = reply.ok && !reply.body.value("access_token").toString().isEmpty();
    if (ok && !m_refreshToken.isEmpty())
      adopt(reply.body, true);
    else if (reply.httpStatus >= 400 && reply.httpStatus < 500) {
      forget();
      setStatus("The Spotify sign-in expired. Sign in again.");
    }
    auto waiting = std::exchange(m_waiting, {});
    for (const auto &callback : waiting)
      callback(ok);
  });
}

void SpotifyAuth::loadAccount(std::function<void(bool)> done) {
  QNetworkRequest request{QUrl(apiUrl() + "/me")};
  request.setRawHeader("Authorization", ("Bearer " + m_accessToken).toUtf8());
  request.setTransferTimeout(20000);
  auto *reply = m_network.get(request);
  connect(reply, &QNetworkReply::finished, this, [this, reply, done] {
    reply->deleteLater();
    const auto body = QJsonDocument::fromJson(reply->readAll()).object().toVariantMap();
    const bool ok = reply->error() == QNetworkReply::NoError && !body.value("id").toString().isEmpty();
    if (ok) {
      const auto name = body.value("display_name").toString();
      m_account = name.isEmpty() ? body.value("id").toString() : name;
      m_product = body.value("product").toString();
      emit changed();
    }
    done(ok);
  });
}

void SpotifyAuth::withToken(std::function<void(const QString &, const QString &)> done) {
  if (m_refreshToken.isEmpty()) {
    done({}, "Sign in to Spotify first.");
    return;
  }
  if (!m_accessToken.isEmpty() && QDateTime::currentDateTimeUtc().secsTo(m_expiresAt) > refreshMarginSeconds) {
    done(m_accessToken, {});
    return;
  }
  refresh([this, done](bool ok) {
    if (ok)
      done(m_accessToken, {});
    else
      done({}, m_refreshToken.isEmpty() ? "The Spotify sign-in expired. Sign in again." : "Could not reach Spotify.");
  });
}

void SpotifyAuth::forget() {
  m_refreshToken.clear();
  m_accessToken.clear();
  m_account.clear();
  m_product.clear();
  m_expiresAt = {};
  if (keyringAvailable())
    Keyring::run(this, clearArgs(), {}, [](bool, QByteArray) {});
  emit changed();
}

void SpotifyAuth::signOut() {
  stopListening();
  m_busy = false;
  forget();
  setStatus({});
}
