#pragma once
#include <QByteArray>
#include <QObject>
#include <QStringList>
#include <functional>

namespace Keyring {
bool available();
void run(QObject *parent, const QStringList &args, const QByteArray &input,
         std::function<void(bool ok, QByteArray output)> done);
}
