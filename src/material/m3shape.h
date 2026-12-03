#pragma once
#include <QPainterPath>
#include <QRectF>
#include <QStringList>

namespace m3 {

QStringList shapeNames();
bool hasShape(const QString &name);

QList<double> shapeOutline(const QString &name, int steps);

QPainterPath shapePath(const QString &name, const QRectF &bounds,
                       const QString &toName = {}, double progress = 0);

QList<double> shapeOffset(const QString &name, const QString &toName,
                          double progress, double margin, int steps);

}
