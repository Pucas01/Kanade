#include "core/keyring.h"
#include <QProcess>
#include <QStandardPaths>
#include <QTimer>
#include <memory>

namespace Keyring {

bool available() { return !QStandardPaths::findExecutable("secret-tool").isEmpty(); }

void run(QObject *parent, const QStringList &args, const QByteArray &input,
         std::function<void(bool, QByteArray)> done) {
  auto *process = new QProcess(parent);
  auto *timer = new QTimer(process);
  timer->setSingleShot(true);
  auto finished = std::make_shared<bool>(false);
  auto finish = [process, finished, done](bool ok) {
    if (*finished)
      return;
    *finished = true;
    done(ok, process->readAllStandardOutput());
    process->deleteLater();
  };
  QObject::connect(process, &QProcess::errorOccurred, parent, [finish](QProcess::ProcessError error) {
    if (error == QProcess::FailedToStart)
      finish(false);
  });
  QObject::connect(process, qOverload<int, QProcess::ExitStatus>(&QProcess::finished), parent,
                   [finish](int code, QProcess::ExitStatus status) {
                     finish(code == 0 && status == QProcess::NormalExit);
                   });
  QObject::connect(timer, &QTimer::timeout, process, [process] { process->kill(); });
  process->start("secret-tool", args);
  process->write(input);
  process->closeWriteChannel();
  timer->start(15000);
}

}
