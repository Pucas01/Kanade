#include "spotify/spotifyplayer.h"
#include <QDateTime>
#include <QJsonDocument>
#include <QJsonObject>

SpotifyPlayer::SpotifyPlayer(Soloist *soloist, SpotifyApi *api, QObject *parent)
    : QObject(parent), m_soloist(soloist), m_api(api) {
  m_debounce.setSingleShot(true);
  m_debounce.setInterval(stateDebounceMs);
  connect(&m_debounce, &QTimer::timeout, this, [this] { command("get_state"); });
  m_tick.setInterval(1000);
  connect(&m_tick, &QTimer::timeout, this, [this] {
    emit progressed();
    if (m_playing && m_duration > 0 && position() >= m_duration + 500 && !m_finishedSent) {
      m_finishedSent = true;
      emit finished();
    }
  });
  connect(m_soloist, &Soloist::message, this, &SpotifyPlayer::onEvent);
  connect(m_soloist, &Soloist::connectedChanged, this, [this] {
    if (m_soloist->socket()->state() == QAbstractSocket::ConnectedState)
      return;
    m_deviceId.clear();
    if (active() && (m_playing || m_starting))
      fail("Soloist stopped. Start it again in Settings, Spotify.");
  });
}

QString SpotifyPlayer::commandJson(const QString &command, const QVariantMap &fields) {
  QJsonObject object{{"type", "command"}, {"command", command}};
  for (auto it = fields.begin(); it != fields.end(); ++it)
    object.insert(it.key(), QJsonValue::fromVariant(it.value()));
  return QString::fromUtf8(QJsonDocument(object).toJson(QJsonDocument::Compact));
}

qint64 SpotifyPlayer::position() const {
  if (!m_playing)
    return m_positionMs;
  const auto elapsed = qint64(double(QDateTime::currentMSecsSinceEpoch() - m_stamp) * m_speed);
  const auto value = m_positionMs + qMax<qint64>(0, elapsed);
  return m_duration > 0 ? qMin(value, m_duration) : value;
}

void SpotifyPlayer::command(const QString &name, const QVariantMap &fields) {
  if (m_soloist->socket()->state() == QAbstractSocket::ConnectedState)
    m_soloist->socket()->sendTextMessage(commandJson(name, fields));
}

void SpotifyPlayer::fail(const QString &message) {
  m_starting = false;
  m_playing = false;
  m_tick.stop();
  emit failed(message);
  emit transportChanged();
}

void SpotifyPlayer::play(const QVariantMap &track, qint64 from) {
  const auto uri = track.value("spotifyUri").toString();
  if (uri.isEmpty()) {
    fail("This Spotify song cannot be played.");
    return;
  }
  if (m_soloist->state() != "ready") {
    fail(m_soloist->state() == "pairing" ? "Choose Soloist in Spotify's device list once, then try again."
                                         : "Start Soloist in Settings, Spotify to play Spotify songs.");
    return;
  }
  m_uri = uri;
  m_duration = track.value("seconds").toLongLong() * 1000;
  m_positionMs = from;
  m_stamp = QDateTime::currentMSecsSinceEpoch();
  m_playing = false;
  m_starting = true;
  m_finishedSent = false;
  const auto token = ++m_token;
  emit transportChanged();
  const auto start = [this, uri, from, token] {
    m_api->play(m_deviceId, uri, from, [this, token](const QString &error) {
      if (token != m_token)
        return;
      if (!error.isEmpty()) {
        m_deviceId.clear();
        fail(error);
      }
    });
  };
  if (!m_deviceId.isEmpty()) {
    start();
    return;
  }
  m_api->devices([this, token, start](const QJsonArray &devices, const QString &error) {
    if (token != m_token)
      return;
    if (!error.isEmpty()) {
      fail(error);
      return;
    }
    for (const auto &v : devices) {
      const auto device = v.toObject();
      if (device.value("name").toString() == m_soloist->deviceName()) {
        m_deviceId = device.value("id").toString();
        break;
      }
    }
    if (m_deviceId.isEmpty()) {
      fail(QString("Spotify does not list “%1” yet. Choose it in the Spotify app once.").arg(m_soloist->deviceName()));
      return;
    }
    start();
  });
}

void SpotifyPlayer::pause() { command("pause"); }

void SpotifyPlayer::resume() { command("play"); }

void SpotifyPlayer::seek(qint64 milliseconds) {
  m_positionMs = milliseconds;
  m_stamp = QDateTime::currentMSecsSinceEpoch();
  command("seek", {{"position_ms", double(milliseconds)}});
  emit transportChanged();
}

void SpotifyPlayer::setVolume(double volume) { command("set_volume", {{"volume", qBound(0, int(volume * 100 + 0.5), 100)}}); }

void SpotifyPlayer::release() {
  if (m_playing || m_starting)
    command("pause");
  ++m_token;
  m_uri.clear();
  m_playing = false;
  m_starting = false;
  m_tick.stop();
  m_debounce.stop();
}

void SpotifyPlayer::requestState() {
  if (!m_debounce.isActive())
    m_debounce.start();
}

void SpotifyPlayer::onEvent(const QVariantMap &event) {
  if (!active())
    return;
  const auto type = event.value("type").toString();
  if (type == "playback_state")
    applyState(event);
  else if (type == "track_changed" || type == "playback_changed" || type == "volume_changed" || type == "options_changed")
    requestState();
  else if (type == "error" && m_starting)
    fail("Soloist could not play that song.");
}

void SpotifyPlayer::applyState(const QVariantMap &state) {
  const auto item = state.value("item").toMap();
  const auto uri = item.value("uri").toString();
  const bool playing = state.value("status").toString() == "playing";
  if (!uri.isEmpty() && uri != m_uri) {
    if (m_starting)
      return;
    if (!m_finishedSent) {
      m_finishedSent = true;
      m_playing = false;
      m_tick.stop();
      emit transportChanged();
      emit finished();
    }
    return;
  }
  const auto position = state.value("position").toMap();
  if (position.contains("position_ms")) {
    m_positionMs = position.value("position_ms").toLongLong();
    m_stamp = position.value("timestamp_ms").toLongLong();
    if (m_stamp <= 0)
      m_stamp = QDateTime::currentMSecsSinceEpoch();
    m_speed = qBound(0.0, position.value("speed", 1.0).toDouble(), 4.0);
  }
  const auto length = item.value("decorations").toMap().value("playback").toMap().value("duration_ms").toLongLong();
  if (length > 0)
    m_duration = length;
  if (playing) {
    m_starting = false;
    if (!m_playing) {
      m_playing = true;
      m_tick.start();
    }
  } else if (!m_starting && m_playing) {
    m_playing = false;
    m_tick.stop();
    const auto at = state.value("position").toMap().value("position_ms").toLongLong();
    if (m_duration > 0 && at >= m_duration - endWindowMs && !m_finishedSent) {
      m_finishedSent = true;
      emit transportChanged();
      emit finished();
      return;
    }
  }
  emit transportChanged();
}
