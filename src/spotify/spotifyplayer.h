#pragma once
#include "spotify/soloist.h"
#include "spotify/spotifyapi.h"
#include <QElapsedTimer>
#include <QObject>
#include <QTimer>
#include <QVariantMap>

class SpotifyPlayer : public QObject {
  Q_OBJECT
public:
  static constexpr qint64 endWindowMs = 2000;
  static constexpr int stateDebounceMs = 120;

  SpotifyPlayer(Soloist *soloist, SpotifyApi *api, QObject *parent = nullptr);

  static bool owns(const QVariantMap &track) { return track.value("source") == "spotify" && !track.value("spotifyUri").toString().isEmpty(); }
  static QString commandJson(const QString &command, const QVariantMap &fields = {});

  bool active() const { return !m_uri.isEmpty(); }
  bool playing() const { return m_playing; }
  bool starting() const { return m_starting; }
  qint64 position() const;
  qint64 duration() const { return m_duration; }

  void play(const QVariantMap &track, qint64 from);
  void pause();
  void resume();
  void seek(qint64 milliseconds);
  void setVolume(double volume);
  void release();

signals:
  void transportChanged();
  void progressed();
  void finished();
  void failed(const QString &message);

private:
  void command(const QString &name, const QVariantMap &fields = {});
  void onEvent(const QVariantMap &event);
  void applyState(const QVariantMap &state);
  void requestState();
  void begin(const QString &uri, qint64 from);
  void fail(const QString &message);

  Soloist *m_soloist;
  SpotifyApi *m_api;
  QString m_uri, m_deviceId;
  bool m_playing = false, m_starting = false, m_finishedSent = false;
  qint64 m_positionMs = 0, m_stamp = 0, m_duration = 0;
  double m_speed = 1.0;
  quint64 m_token = 0;
  QTimer m_debounce, m_tick;
};
