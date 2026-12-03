#include "core/backend.h"

void Backend::wireSpotify() {
  connect(&m_outputTap, &OutputTap::buffer, this, [this](const QAudioBuffer &buffer) {
    if (m_remote)
      meter(buffer);
  });
  connect(this, &Backend::settingsChanged, this, &Backend::updateOutputTap);
  connect(&m_spotifyPlayer, &SpotifyPlayer::transportChanged, this, [this] {
    updateOutputTap();
    if (!m_remote)
      return;
    if (m_spotifyPlayer.playing()) {
      m_wantPlay = true;
      m_stopped = false;
      m_resolving = false;
      if (m_uiActive)
        m_positionTick.start();
      recordHistory();
      notifyTrack();
    } else if (!m_spotifyPlayer.starting()) {
      m_positionTick.stop();
      resetAudioLevels();
      m_savedPosition = m_spotifyPlayer.position();
      m_wantPlay = false;
    }
    emit positionChanged();
    emit playbackChanged();
  });
  connect(&m_spotifyPlayer, &SpotifyPlayer::progressed, this, [this] {
    if (!m_remote)
      return;
    if (m_sleepAtEnd)
      updateSleepGain();
    considerScrobble();
  });
  connect(&m_spotifyPlayer, &SpotifyPlayer::finished, this, [this] {
    if (m_remote)
      trackEnded();
  });
  connect(&m_spotifyPlayer, &SpotifyPlayer::failed, this, [this](const QString &message) {
    if (!m_remote)
      return;
    m_wantPlay = false;
    m_resolving = false;
    m_positionTick.stop();
    notifyError(message, "play");
    emit playbackChanged();
  });
  auto signedIn = std::make_shared<bool>(m_spotify.signedIn());
  connect(&m_spotify, &SpotifyAuth::changed, this, [this, signedIn] {
    if (*signedIn == m_spotify.signedIn())
      return;
    *signedIn = m_spotify.signedIn();
    if (!*signedIn && current().value("source") == "spotify")
      stop();
    m_spotifyLiked.clear();
    m_spotifyPlaylists.clear();
    if (*signedIn)
      refreshSpotifyPlaylists();
    emit sourceChanged();
    emit libraryChanged();
    if (!*signedIn && (m_libraryId.startsWith("sp-") || m_request.value("source") == "spotify"))
      home();
    if (*signedIn && source() == "spotify") {
      if (m_page == "library")
        library("sp-liked");
      else if (m_page == "home" || m_page.isEmpty())
        home();
    }
  });
  if (*signedIn)
    refreshSpotifyPlaylists();
  connect(this, &Backend::trackChanged, this, [this] {
    const auto track = current();
    if (!SpotifyPlayer::owns(track))
      return;
    const auto id = track.value("id").toString();
    m_spotifyApi.saved({track.value("spotifyUri").toString()}, [this, id](const QList<bool> &flags, const QString &error) {
      if (!error.isEmpty() || flags.isEmpty())
        return;
      if (flags.first())
        m_spotifyLiked.insert(id);
      else
        m_spotifyLiked.remove(id);
      emit libraryChanged();
    });
  });
}

void Backend::refreshSpotifyPlaylists() {
  if (!m_spotify.signedIn())
    return;
  m_spotifyApi.libraryPlaylists(12, [this](const QVariantList &items, const QString &error) {
    if (!error.isEmpty())
      return;
    m_spotifyPlaylists = items;
    emit libraryChanged();
  });
}

void Backend::setSource(const QString &value) {
  const QString wanted = value == "spotify" ? "spotify" : "youtube";
  if (wanted == "spotify" && !m_spotify.signedIn())
    return;
  if (m_settings.value("source", "youtube").toString() == wanted)
    return;
  m_settings.setValue("source", wanted);
  emit sourceChanged();
  emit libraryChanged();
  const bool spotify = wanted == "spotify";
  if (m_page == "search" && !m_request.value("query").toString().isEmpty())
    search(m_request.value("query").toString(), m_request.value("filter").toString());
  else if (m_page == "library")
    library(spotify ? "sp-liked" : "favorites");
  else
    home();
}

void Backend::catalogRequest(const QVariantMap &req, Callback done) {
  if (req.value("source") == "spotify") {
    m_spotifyApi.run(req, std::move(done));
    return;
  }
  if (req.contains("cookies")) {
    youtubeRequest("catalog", req, std::move(done));
    return;
  }
  request("catalog", req, std::move(done));
}

void Backend::browseSpotifyLibrary(const QString &kind) {
  const QString title = kind == "sp-liked" ? "Liked songs" : kind == "sp-playlists" ? "Playlists" : kind == "sp-albums" ? "Albums" : "Artists";
  navigate("library", title, m_page != "library", "library:" + kind);
  m_libraryId = kind;
  m_busy = true;
  emit catalogChanged();
  m_spotifyApi.run({{"op", kind}, {"source", "spotify"}}, [this, kind](const QVariantMap &data) {
    m_busy = false;
    if (m_libraryId != kind)
      return;
    if (!data.value("ok").toBool())
      notifyError(data.value("error").toString(), "catalog");
    else
      m_results.assign(data.value("items").toList());
    emit catalogChanged();
  });
}

void Backend::toggleSpotifyLike(const QVariantMap &item) {
  const auto id = item.value("id").toString();
  const auto uri = item.value("spotifyUri").toString();
  if (uri.isEmpty())
    return;
  const bool want = !m_spotifyLiked.contains(id);
  if (want)
    m_spotifyLiked.insert(id);
  else
    m_spotifyLiked.remove(id);
  emit libraryChanged();
  emit toast(want ? "Added to Spotify liked songs" : "Removed from Spotify liked songs");
  m_spotifyApi.setSaved(uri, want, [this, id, want](const QString &error) {
    if (error.isEmpty())
      return;
    if (want)
      m_spotifyLiked.remove(id);
    else
      m_spotifyLiked.insert(id);
    emit libraryChanged();
    emit toast("Could not update Spotify liked songs");
  });
}
