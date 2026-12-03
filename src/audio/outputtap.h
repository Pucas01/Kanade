#pragma once
#include <QAudioBuffer>
#include <QAudioFormat>
#include <QProcess>
#include <QTimer>

class OutputTap : public QObject {
  Q_OBJECT
public:
  explicit OutputTap(QObject *parent = nullptr);
  ~OutputTap() override;
  void setRunning(bool running);
  bool running() const { return m_process.state() != QProcess::NotRunning; }
signals:
  void buffer(const QAudioBuffer &buffer);

private:
  void start();
  QProcess m_process;
  QTimer m_retry;
  QAudioFormat m_format;
  QByteArray m_pending;
  qint64 m_frames = 0;
  bool m_wanted = false;
  int m_failures = 0;
};
