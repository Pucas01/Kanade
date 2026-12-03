#pragma once
#include <QDateTime>
#include <QNetworkAccessManager>
#include <QObject>
#include <QSettings>
#include <QString>
#include <QTcpServer>
#include <QTimer>
#include <functional>

class SpotifyAuth : public QObject {
  Q_OBJECT
  Q_PROPERTY(QString clientId READ clientId NOTIFY changed)
  Q_PROPERTY(QString account READ account NOTIFY changed)
  Q_PROPERTY(QString product READ product NOTIFY changed)
  Q_PROPERTY(QString status READ status NOTIFY changed)
  Q_PROPERTY(bool signedIn READ signedIn NOTIFY changed)
  Q_PROPERTY(bool busy READ busy NOTIFY changed)
  Q_PROPERTY(bool keyringAvailable READ keyringAvailable CONSTANT)
  Q_PROPERTY(QString redirectUri READ redirectUri CONSTANT)
public:
  static constexpr quint16 redirectPort = 8989;
  static constexpr int loginTimeoutMs = 10 * 60 * 1000;
  static constexpr int refreshMarginSeconds = 90;
  static constexpr int requestLineLimit = 8 * 1024;
  static constexpr int requestTimeoutMs = 5000;

  explicit SpotifyAuth(QObject *parent = nullptr, bool restore = true);
  ~SpotifyAuth() override;

  static QString authorizeUrl() { return "https://accounts.spotify.com/authorize"; }
  static QString tokenUrl() { return "https://accounts.spotify.com/api/token"; }
  static QString apiUrl() { return "https://api.spotify.com/v1"; }
  static QString redirectUri() { return QString("http://127.0.0.1:%1/login").arg(redirectPort); }
  static QStringList scopes();
  static bool validClientId(const QString &id);
  static QByteArray randomToken(int bytes);
  static QByteArray challengeFor(const QByteArray &verifier);
  static QString parseRedirect(const QByteArray &requestLine, const QByteArray &expectedState, QString *error);

  QString clientId() const { return m_settings.value("spotify/clientId").toString(); }
  QString account() const { return m_account; }
  QString product() const { return m_product; }
  QString status() const { return m_status; }
  bool signedIn() const { return !m_refreshToken.isEmpty() && !m_account.isEmpty(); }
  bool busy() const { return m_busy; }
  bool keyringAvailable() const;

  Q_INVOKABLE void setClientId(const QString &id);
  Q_INVOKABLE void signIn();
  Q_INVOKABLE void cancel();
  Q_INVOKABLE void copyRedirectUri();
  Q_INVOKABLE void signOut();

  void withToken(std::function<void(const QString &token, const QString &error)> done);

signals:
  void changed();

private:
  struct Reply {
    bool ok = false;
    int httpStatus = 0;
    QVariantMap body;
  };
  void setStatus(const QString &text);
  void stopListening();
  void onConnection();
  void finishLogin(const QString &code, const QString &error);
  void exchange(const QString &code);
  void refresh(std::function<void(bool ok)> done);
  void adopt(const QVariantMap &body, bool persist);
  void storeRefreshToken();
  void loadAccount(std::function<void(bool ok)> done);
  void forget();
  QString messageFor(const Reply &reply) const;
  void post(const QByteArray &body, std::function<void(const Reply &)> done);

  QSettings m_settings;
  QNetworkAccessManager m_network;
  QTcpServer m_listener;
  QTimer m_loginTimeout;
  QByteArray m_verifier, m_state;
  QString m_refreshToken, m_accessToken, m_account, m_product, m_status;
  QDateTime m_expiresAt;
  bool m_busy = false;
  bool m_refreshing = false;
  QList<std::function<void(bool)>> m_waiting;
};
