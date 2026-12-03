#pragma once
#include "spotify/spotifyauth.h"
#include <QJsonArray>
#include <QJsonObject>
#include <QNetworkAccessManager>
#include <QObject>
#include <QUrlQuery>
#include <QVariantMap>
#include <functional>

class SpotifyApi : public QObject {
  Q_OBJECT
public:
  using Done = std::function<void(const QVariantMap &data)>;
  static constexpr int pageSize = 50;
  static constexpr int searchPageSize = 10;

  explicit SpotifyApi(SpotifyAuth *auth, QObject *parent = nullptr);
  ~SpotifyApi() override;

  void run(const QVariantMap &request, Done done);
  void cancel();
  void libraryPlaylists(int limit, std::function<void(const QVariantList &items, const QString &error)> done);
  void devices(std::function<void(const QJsonArray &devices, const QString &error)> done);
  void play(const QString &deviceId, const QString &uri, qint64 positionMs, std::function<void(const QString &error)> done);
  void setSaved(const QString &uri, bool saved, std::function<void(const QString &error)> done);
  void saved(const QStringList &uris, std::function<void(const QList<bool> &flags, const QString &error)> done);

  static QString bestImage(const QJsonArray &images);
  static QVariantMap song(const QJsonObject &track, const QJsonObject &album = {});
  static QVariantMap album(const QJsonObject &album);
  static QVariantMap artist(const QJsonObject &artist);
  static QVariantMap playlist(const QJsonObject &playlist);
  static QString idFromUri(const QString &uri);

private:
  struct Result {
    int status = 0;
    QJsonObject body;
    QJsonArray array;
    QString error;
    int retryAfter = 0;
  };
  using Page = std::function<void(const QVariantList &items, int total, const QString &error)>;
  void request(const QByteArray &method, const QString &path, const QUrlQuery &query, const QByteArray &body,
               std::function<void(const Result &)> done);
  void get(const QString &path, const QUrlQuery &query, std::function<void(const Result &)> done);
  void collect(const QString &path, const QUrlQuery &query, const QString &key, int limit, int pageLimit,
               std::function<QVariantMap(const QJsonObject &)> map, Page done, int offset = 0,
               std::shared_ptr<QVariantList> gathered = {}, std::shared_ptr<quint64> generation = {});
  void homeShelves(Done done);
  void search(const QVariantMap &request, Done done);
  void album(const QVariantMap &request, Done done);
  void playlist(const QVariantMap &request, Done done);
  void artist(const QVariantMap &request, Done done);
  void library(const QString &kind, const QVariantMap &request, Done done);
  void followed(int limit, Page done);
  static QString messageFor(const Result &result);

  SpotifyAuth *m_auth;
  QNetworkAccessManager m_network;
  quint64 m_generation = 0;
};
