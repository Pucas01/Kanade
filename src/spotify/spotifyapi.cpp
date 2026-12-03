#include "spotify/spotifyapi.h"
#include <QJsonDocument>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QSet>

namespace {
QString joinNames(const QJsonArray &artists) {
  QStringList names;
  for (const auto &a : artists)
    names << a.toObject().value("name").toString();
  return names.join(", ");
}

QVariantMap failure(const QString &error) { return {{"ok", false}, {"error", error}}; }

struct Gather {
  int pending = 0;
  QVariantMap data;
  QStringList errors;
};
}

SpotifyApi::SpotifyApi(SpotifyAuth *auth, QObject *parent) : QObject(parent), m_auth(auth) {}

SpotifyApi::~SpotifyApi() {
  for (auto *reply : m_network.findChildren<QNetworkReply *>()) {
    reply->disconnect(this);
    reply->abort();
  }
}

void SpotifyApi::cancel() { ++m_generation; }

QString SpotifyApi::idFromUri(const QString &uri) { return uri.section(':', -1); }

QString SpotifyApi::bestImage(const QJsonArray &images) {
  QString best;
  int bestWidth = 0;
  for (const auto &v : images) {
    const auto image = v.toObject();
    const int width = image.value("width").toInt(0);
    const auto url = image.value("url").toString();
    if (url.isEmpty())
      continue;
    const bool better = best.isEmpty() || (bestWidth < 300 && width > bestWidth) || (width >= 300 && (bestWidth < 300 || width < bestWidth));
    if (better) {
      best = url;
      bestWidth = width;
    }
  }
  return best;
}

QVariantMap SpotifyApi::song(const QJsonObject &track, const QJsonObject &parent) {
  const auto id = track.value("id").toString();
  if (id.isEmpty() || track.value("type").toString("track") != "track")
    return {};
  const auto album = track.contains("album") ? track.value("album").toObject() : parent;
  const auto artists = track.value("artists").toArray();
  return {{"id", "sp_" + id},
          {"spotifyUri", track.value("uri").toString()},
          {"source", "spotify"},
          {"kind", "song"},
          {"title", track.value("name").toString()},
          {"artist", joinNames(artists)},
          {"artistId", artists.isEmpty() ? QString() : artists.first().toObject().value("id").toString()},
          {"album", album.value("name").toString()},
          {"albumId", album.value("id").toString()},
          {"art", bestImage(album.value("images").toArray())},
          {"seconds", track.value("duration_ms").toInt() / 1000},
          {"discNumber", track.value("disc_number").toInt(1)},
          {"explicit", track.value("explicit").toBool()},
          {"available", track.value("is_playable").toBool(true)},
          {"videoId", QString()},
          {"browseId", QString()}};
}

QVariantMap SpotifyApi::album(const QJsonObject &album) {
  const auto id = album.value("id").toString();
  if (id.isEmpty())
    return {};
  const auto artists = album.value("artists").toArray();
  return {{"id", "spa_" + id},
          {"browseId", id},
          {"source", "spotify"},
          {"kind", "album"},
          {"title", album.value("name").toString()},
          {"artist", joinNames(artists)},
          {"artistId", artists.isEmpty() ? QString() : artists.first().toObject().value("id").toString()},
          {"year", album.value("release_date").toString().left(4)},
          {"art", bestImage(album.value("images").toArray())},
          {"available", true}};
}

QVariantMap SpotifyApi::artist(const QJsonObject &artist) {
  const auto id = artist.value("id").toString();
  if (id.isEmpty())
    return {};
  return {{"id", "spr_" + id},
          {"browseId", id},
          {"artistId", id},
          {"source", "spotify"},
          {"kind", "artist"},
          {"title", artist.value("name").toString()},
          {"art", bestImage(artist.value("images").toArray())},
          {"available", true}};
}

QVariantMap SpotifyApi::playlist(const QJsonObject &playlist) {
  const auto id = playlist.value("id").toString();
  if (id.isEmpty())
    return {};
  return {{"id", "spp_" + id},
          {"browseId", id},
          {"source", "spotify"},
          {"kind", "playlist"},
          {"title", playlist.value("name").toString()},
          {"artist", playlist.value("owner").toObject().value("display_name").toString()},
          {"art", bestImage(playlist.value("images").toArray())},
          {"available", true}};
}

QString SpotifyApi::messageFor(const Result &result) {
  switch (result.status) {
  case 0:
    return "Could not reach Spotify.";
  case 401:
    return "The Spotify sign-in is no longer valid. Sign in again in Settings.";
  case 403:
    return "Spotify refused this. It may need Premium, or Kanade may lack a permission.";
  case 404:
    return "Spotify could not find that.";
  case 429:
    return QString("Spotify asked Kanade to slow down. Try again in %1 seconds.").arg(qMax(1, result.retryAfter));
  default:
    return QString("Spotify returned an error (%1).").arg(result.status);
  }
}

void SpotifyApi::request(const QByteArray &method, const QString &path, const QUrlQuery &query, const QByteArray &body,
                         std::function<void(const Result &)> done) {
  m_auth->withToken([this, method, path, query, body, done](const QString &token, const QString &error) {
    if (!error.isEmpty()) {
      Result result;
      result.error = error;
      result.status = error.contains("Sign in") || error.contains("expired") ? 401 : 0;
      done(result);
      return;
    }
    QUrl url(SpotifyAuth::apiUrl() + path);
    url.setQuery(query);
    QNetworkRequest req(url);
    req.setRawHeader("Authorization", ("Bearer " + token).toUtf8());
    req.setTransferTimeout(20000);
    if (!body.isEmpty())
      req.setHeader(QNetworkRequest::ContentTypeHeader, "application/json");
    auto *reply = method == "GET" ? m_network.get(req) : m_network.sendCustomRequest(req, method, body);
    connect(reply, &QNetworkReply::finished, this, [reply, done] {
      reply->deleteLater();
      Result result;
      result.status = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
      result.retryAfter = reply->rawHeader("Retry-After").toInt();
      const auto doc = QJsonDocument::fromJson(reply->readAll());
      result.body = doc.object();
      result.array = doc.array();
      if (result.status < 200 || result.status >= 300)
        result.error = messageFor(result);
      done(result);
    });
  });
}

void SpotifyApi::get(const QString &path, const QUrlQuery &query, std::function<void(const Result &)> done) {
  request("GET", path, query, {}, std::move(done));
}

void SpotifyApi::collect(const QString &path, const QUrlQuery &query, const QString &key, int limit, int pageLimit,
                         std::function<QVariantMap(const QJsonObject &)> map, Page done, int offset,
                         std::shared_ptr<QVariantList> gathered, std::shared_ptr<quint64>) {
  if (!gathered)
    gathered = std::make_shared<QVariantList>();
  auto page = query;
  page.removeAllQueryItems("limit");
  page.removeAllQueryItems("offset");
  page.addQueryItem("limit", QString::number(qMin(pageLimit, qMax(1, limit - int(gathered->size())))));
  page.addQueryItem("offset", QString::number(offset));
  get(path, page, [=](const Result &result) {
    if (!result.error.isEmpty()) {
      done({}, 0, result.error);
      return;
    }
    const auto container = key.isEmpty() ? result.body : result.body.value(key).toObject();
    const auto items = container.value("items").toArray();
    for (const auto &v : items) {
      const auto mapped = map(v.toObject());
      if (!mapped.isEmpty())
        gathered->append(mapped);
    }
    const int total = container.value("total").toInt();
    const int next = offset + int(items.size());
    if (gathered->size() < limit && !items.isEmpty() && next < total)
      collect(path, query, key, limit, pageLimit, map, done, next, gathered);
    else
      done(*gathered, total, {});
  });
}

void SpotifyApi::libraryPlaylists(int limit, std::function<void(const QVariantList &items, const QString &error)> done) {
  collect("/me/playlists", {}, {}, limit, pageSize, [](const QJsonObject &o) { return playlist(o); },
          [done](const QVariantList &items, int, const QString &error) { done(items, error); });
}

void SpotifyApi::run(const QVariantMap &req, Done done) {
  const auto generation = ++m_generation;
  auto guarded = [this, generation, done](const QVariantMap &data) {
    if (generation == m_generation)
      done(data);
  };
  const auto op = req.value("op").toString();
  if (op == "home")
    homeShelves(guarded);
  else if (op == "search")
    search(req, guarded);
  else if (op == "album")
    album(req, guarded);
  else if (op == "playlist")
    playlist(req, guarded);
  else if (op == "artist")
    artist(req, guarded);
  else if (op.startsWith("sp-"))
    library(op, req, guarded);
  else
    guarded(failure("Unknown Spotify request."));
}

void SpotifyApi::followed(int limit, Page done) {
  auto gathered = std::make_shared<QVariantList>();
  auto step = std::make_shared<std::function<void(const QString &)>>();
  *step = [this, limit, done, gathered, step](const QString &after) {
    QUrlQuery query;
    query.addQueryItem("type", "artist");
    query.addQueryItem("limit", QString::number(qMin(pageSize, limit - int(gathered->size()))));
    if (!after.isEmpty())
      query.addQueryItem("after", after);
    get("/me/following", query, [gathered, step, limit, done](const Result &result) {
      if (!result.error.isEmpty()) {
        done({}, 0, result.error);
        return;
      }
      const auto artists = result.body.value("artists").toObject();
      for (const auto &v : artists.value("items").toArray()) {
        const auto mapped = SpotifyApi::artist(v.toObject());
        if (!mapped.isEmpty())
          gathered->append(mapped);
      }
      const auto next = artists.value("cursors").toObject().value("after").toString();
      if (gathered->size() < limit && !next.isEmpty())
        (*step)(next);
      else
        done(*gathered, artists.value("total").toInt(), {});
    });
  };
  (*step)({});
}

void SpotifyApi::library(const QString &kind, const QVariantMap &req, Done done) {
  const int limit = qBound(1, req.value("limit", 2000).toInt(), 5000);
  Page finish = [done](const QVariantList &items, int total, const QString &error) {
    if (!error.isEmpty()) {
      done(failure(error));
      return;
    }
    done({{"ok", true}, {"items", items}, {"total", total}});
  };
  if (kind == "sp-liked")
    collect("/me/tracks", {}, {}, limit, pageSize, [](const QJsonObject &o) { return song(o.value("track").toObject()); }, finish);
  else if (kind == "sp-playlists")
    collect("/me/playlists", {}, {}, limit, pageSize, [](const QJsonObject &o) { return playlist(o); }, finish);
  else if (kind == "sp-albums")
    collect("/me/albums", {}, {}, limit, pageSize, [](const QJsonObject &o) { return album(o.value("album").toObject()); }, finish);
  else if (kind == "sp-artists")
    followed(limit, finish);
  else
    done(failure("Unknown Spotify library."));
}

void SpotifyApi::homeShelves(Done done) {
  auto state = std::make_shared<Gather>();
  state->pending = 4;
  auto shelves = std::make_shared<QVariantMap>();
  auto settle = [state, shelves, done](const QString &key, const QVariantList &items, const QString &error) {
    if (!error.isEmpty())
      state->errors << error;
    else if (!items.isEmpty())
      shelves->insert(key, items);
    if (--state->pending > 0)
      return;
    QVariantList sections;
    const QList<QPair<QString, QString>> order{{"recent", "Recently played"}, {"playlists", "Your playlists"}, {"albums", "Your albums"}, {"artists", "Artists you follow"}};
    for (const auto &entry : order)
      if (shelves->contains(entry.first))
        sections.append(QVariantMap{{"title", entry.second}, {"items", shelves->value(entry.first)}});
    if (sections.isEmpty() && !state->errors.isEmpty())
      done(failure(state->errors.first()));
    else
      done({{"ok", true}, {"sections", sections}});
  };
  QUrlQuery recent;
  recent.addQueryItem("limit", "30");
  get("/me/player/recently-played", recent, [settle](const Result &result) {
    QVariantList songs;
    QSet<QString> seen;
    for (const auto &v : result.body.value("items").toArray()) {
      const auto mapped = song(v.toObject().value("track").toObject());
      if (mapped.isEmpty() || seen.contains(mapped.value("id").toString()))
        continue;
      seen.insert(mapped.value("id").toString());
      songs.append(mapped);
      if (songs.size() >= 20)
        break;
    }
    settle("recent", songs, result.error);
  });
  collect("/me/playlists", {}, {}, 12, pageSize, [](const QJsonObject &o) { return playlist(o); },
          [settle](const QVariantList &items, int, const QString &error) { settle("playlists", items, error); });
  collect("/me/albums", {}, {}, 12, pageSize, [](const QJsonObject &o) { return album(o.value("album").toObject()); },
          [settle](const QVariantList &items, int, const QString &error) { settle("albums", items, error); });
  followed(12, [settle](const QVariantList &items, int, const QString &error) { settle("artists", items, error); });
}

void SpotifyApi::search(const QVariantMap &req, Done done) {
  const auto filter = req.value("filter").toString();
  const QString type = filter == "albums" ? "album" : filter == "artists" ? "artist" : filter == "playlists" ? "playlist" : "track";
  const int limit = qBound(1, req.value("limit", 30).toInt(), 200);
  QUrlQuery query;
  query.addQueryItem("q", req.value("query").toString());
  query.addQueryItem("type", type);
  std::function<QVariantMap(const QJsonObject &)> map;
  if (type == "track")
    map = [](const QJsonObject &o) { return song(o); };
  else if (type == "album")
    map = [](const QJsonObject &o) { return album(o); };
  else if (type == "artist")
    map = [](const QJsonObject &o) { return artist(o); };
  else
    map = [](const QJsonObject &o) { return playlist(o); };
  collect("/search", query, type + "s", limit, searchPageSize, map,
          [done](const QVariantList &items, int, const QString &error) {
            if (!error.isEmpty())
              done(failure(error));
            else
              done({{"ok", true}, {"items", items}});
          });
}

void SpotifyApi::album(const QVariantMap &req, Done done) {
  const auto id = req.value("id").toString();
  get("/albums/" + id, {}, [this, id, done](const Result &meta) {
    if (!meta.error.isEmpty()) {
      done(failure(meta.error));
      return;
    }
    const auto info = meta.body;
    collect("/albums/" + id + "/tracks", {}, {}, 500, pageSize, [info](const QJsonObject &o) { return song(o, info); },
            [info, done](const QVariantList &items, int, const QString &error) {
              if (!error.isEmpty()) {
                done(failure(error));
                return;
              }
              const auto summary = album(info);
              done({{"ok", true},
                    {"title", summary.value("title")},
                    {"artist", summary.value("artist")},
                    {"year", summary.value("year")},
                    {"art", summary.value("art")},
                    {"items", items},
                    {"total", items.size()}});
            });
  });
}

void SpotifyApi::playlist(const QVariantMap &req, Done done) {
  const auto id = req.value("id").toString();
  const int limit = qBound(1, req.value("limit", 50).toInt(), 5000);
  const int skip = qMax(0, req.value("offset", 0).toInt());
  struct State {
    QVariantMap info;
    QMap<int, QVariantList> pages;
    int pending = 0;
    int total = 0;
    bool finished = false;
    bool needMeta = false;
  };
  auto state = std::make_shared<State>();
  state->needMeta = skip == 0;
  state->pending = state->needMeta ? 2 : 1;
  auto finish = [state, done, skip](const QString &error) {
    if (state->finished)
      return;
    if (!error.isEmpty()) {
      state->finished = true;
      done(failure(error.contains("refused") ? "Spotify only shares the songs of playlists you own." : error));
      return;
    }
    if (--state->pending > 0)
      return;
    state->finished = true;
    QVariantList items;
    for (auto it = state->pages.cbegin(); it != state->pages.cend(); ++it)
      items.append(it.value());
    QVariantMap out{{"ok", true}, {"items", items}, {"total", state->total}, {"from", skip}};
    if (state->needMeta) {
      out["title"] = state->info.value("title");
      out["art"] = state->info.value("art");
    }
    done(out);
  };
  auto map = [](const QJsonObject &o) {
    auto track = o.value("item").toObject();
    if (track.isEmpty())
      track = o.value("track").toObject();
    return song(track);
  };
  auto fetch = [this, id, state, map, finish](int offset, int count, bool first, int skipBase, int limitEnd) {
    QUrlQuery query;
    query.addQueryItem("limit", QString::number(count));
    query.addQueryItem("offset", QString::number(offset));
    get("/playlists/" + id + "/items", query, [this, id, state, map, finish, offset, first, skipBase, limitEnd](const Result &result) {
      if (state->finished)
        return;
      if (!result.error.isEmpty()) {
        finish(result.error);
        return;
      }
      QVariantList mapped;
      for (const auto &v : result.body.value("items").toArray()) {
        const auto row = map(v.toObject());
        if (!row.isEmpty())
          mapped.append(row);
      }
      state->pages.insert(offset, mapped);
      if (first) {
        state->total = result.body.value("total").toInt();
        const int end = qMin(limitEnd, state->total);
        std::vector<int> offsets;
        for (int o = offset + pageSize; o < end; o += pageSize)
          offsets.push_back(o);
        state->pending += int(offsets.size());
        for (int o : offsets) {
          QUrlQuery q;
          q.addQueryItem("limit", QString::number(qMin(pageSize, end - o)));
          q.addQueryItem("offset", QString::number(o));
          get("/playlists/" + id + "/items", q, [state, map, finish, o](const Result &page) {
            if (state->finished)
              return;
            if (!page.error.isEmpty()) {
              finish(page.error);
              return;
            }
            QVariantList rows;
            for (const auto &v : page.body.value("items").toArray()) {
              const auto row = map(v.toObject());
              if (!row.isEmpty())
                rows.append(row);
            }
            state->pages.insert(o, rows);
            finish({});
          });
        }
      }
      finish({});
    });
  };
  if (state->needMeta) {
    get("/playlists/" + id, {}, [state, finish](const Result &meta) {
      if (!meta.error.isEmpty()) {
        finish(meta.error);
        return;
      }
      state->info = playlist(meta.body);
      finish({});
    });
  }
  fetch(skip, qMin(pageSize, limit - skip), true, skip, limit);
}

void SpotifyApi::artist(const QVariantMap &req, Done done) {
  const auto id = req.value("id").toString();
  get("/artists/" + id, {}, [this, id, done](const Result &meta) {
    if (!meta.error.isEmpty()) {
      done(failure(meta.error));
      return;
    }
    const auto info = artist(meta.body);
    auto state = std::make_shared<Gather>();
    state->pending = 2;
    auto sections = std::make_shared<QVariantMap>();
    auto settle = [state, sections, info, done]() {
      if (--state->pending > 0)
        return;
      QVariantList list;
      for (const auto &key : {"Songs", "Albums", "Singles"})
        if (sections->contains(key))
          list.append(QVariantMap{{"title", key}, {"items", sections->value(key)}});
      done({{"ok", true}, {"title", info.value("title")}, {"art", info.value("art")}, {"sections", list}});
    };
    QUrlQuery query;
    query.addQueryItem("include_groups", "album,single");
    collect("/artists/" + id + "/albums", query, {}, 100, pageSize,
            [](const QJsonObject &o) {
              auto mapped = album(o);
              if (!mapped.isEmpty())
                mapped.insert("group", o.value("album_type").toString());
              return mapped;
            },
            [sections, settle](const QVariantList &items, int, const QString &) {
              QVariantList albums, singles;
              for (const auto &v : items)
                (v.toMap().value("group") == "single" ? singles : albums).append(v);
              if (!albums.isEmpty())
                sections->insert("Albums", albums);
              if (!singles.isEmpty())
                sections->insert("Singles", singles);
              settle();
            });
    QUrlQuery songs;
    songs.addQueryItem("q", QString("artist:\"%1\"").arg(info.value("title").toString()));
    songs.addQueryItem("type", "track");
    collect("/search", songs, "tracks", 10, searchPageSize,
            [id](const QJsonObject &o) {
              auto mapped = song(o);
              if (mapped.value("artistId").toString() != id)
                return QVariantMap{};
              return mapped;
            },
            [sections, settle](const QVariantList &items, int, const QString &) {
              if (!items.isEmpty())
                sections->insert("Songs", items);
              settle();
            });
  });
}

void SpotifyApi::devices(std::function<void(const QJsonArray &, const QString &)> done) {
  get("/me/player/devices", {}, [done](const Result &result) { done(result.body.value("devices").toArray(), result.error); });
}

void SpotifyApi::play(const QString &deviceId, const QString &uri, qint64 positionMs, std::function<void(const QString &)> done) {
  QUrlQuery query;
  query.addQueryItem("device_id", deviceId);
  const QJsonObject body{{"uris", QJsonArray{uri}}, {"position_ms", double(positionMs)}};
  request("PUT", "/me/player/play", query, QJsonDocument(body).toJson(QJsonDocument::Compact), [done](const Result &result) {
    if (result.error.isEmpty()) {
      done({});
      return;
    }
    done(result.status == 403 ? "Spotify Premium is needed to play." : result.status == 404 ? "Spotify cannot see Soloist right now. Check Settings, Spotify." : result.error);
  });
}

void SpotifyApi::setSaved(const QString &uri, bool saved, std::function<void(const QString &)> done) {
  QUrlQuery query;
  query.addQueryItem("uris", uri);
  request(saved ? "PUT" : "DELETE", "/me/library", query, {}, [done](const Result &result) { done(result.error); });
}

void SpotifyApi::saved(const QStringList &uris, std::function<void(const QList<bool> &, const QString &)> done) {
  QUrlQuery query;
  query.addQueryItem("uris", uris.join(','));
  get("/me/library/contains", query, [done](const Result &result) {
    QList<bool> flags;
    for (const auto &v : result.array)
      flags.append(v.toBool());
    done(flags, result.error);
  });
}
