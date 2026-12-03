#pragma once
#include <QNetworkAccessManager>
#include <QObject>
#include <QSettings>
#include <QTimer>
#include <QVariantMap>
#include <functional>

class Scrobbler : public QObject {
  Q_OBJECT
  Q_PROPERTY(bool enabled READ enabled WRITE setEnabled NOTIFY changed)
  Q_PROPERTY(QString server READ server WRITE setServer NOTIFY changed)
  Q_PROPERTY(QString account READ account NOTIFY changed)
  Q_PROPERTY(QString status READ status NOTIFY changed)
  Q_PROPERTY(bool busy READ busy NOTIFY changed)
  Q_PROPERTY(bool hasToken READ hasToken NOTIFY changed)
  Q_PROPERTY(int pending READ pending NOTIFY changed)
  Q_PROPERTY(bool keyringAvailable READ keyringAvailable CONSTANT)
public:
  explicit Scrobbler(QObject *parent = nullptr, bool restore = true);
  ~Scrobbler() override;

  static constexpr const char *defaultServer = "https://api.listenbrainz.org";
  static constexpr qint64 minimumLength = 30000;
  static constexpr qint64 longestWait = 240000;
  static qint64 thresholdFor(qint64 durationMs);
  static QVariantMap listenFor(const QVariantMap &track, qint64 startedAt);

  bool enabled() const { return m_settings.value("scrobbler/enabled", false).toBool(); }
  void setEnabled(bool on);
  QString server() const { return m_settings.value("scrobbler/server", defaultServer).toString(); }
  void setServer(const QString &value);
  QString account() const { return m_account; }
  QString status() const { return m_status; }
  bool busy() const { return m_busy; }
  bool hasToken() const { return !m_token.isEmpty(); }
  int pending() const { return m_queue.size(); }
  bool keyringAvailable() const;

  Q_INVOKABLE void signIn(const QString &token);
  Q_INVOKABLE void signOut();
  Q_INVOKABLE void retryPending();

  void nowPlaying(const QVariantMap &track);
  void submit(const QVariantMap &track, qint64 startedAt);

signals:
  void changed();

private:
  void send(const QVariantMap &payload, const QString &type,
            std::function<void(bool, const QString &)> done);
  void flush();
  void loadQueue();
  void saveQueue();
  void secret(const QStringList &args, const QByteArray &input,
              std::function<void(bool, QByteArray)> callback);
  void setStatus(const QString &value);

  QSettings m_settings;
  QNetworkAccessManager m_network;
  QString m_token, m_account, m_status;
  bool m_busy = false, m_flushing = false;
  QVariantList m_queue;
  QTimer m_retry;
};
