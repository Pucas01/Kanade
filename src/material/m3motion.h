#pragma once
#include <QVariantList>
#include <QVariantMap>

namespace m3 {

struct Spring {
  int durationMs = 0;
  QVariantList curve;
};

struct SpringTokens {
  double damping;
  double stiffness;
};

double springResponse(double damping, double stiffness, double seconds);
double springVelocity(double damping, double stiffness, double seconds);
double springSettleSeconds(double damping, double stiffness);

Spring spring(double damping, double stiffness);
Spring loadingMorphSpring();

QVariantMap motionScheme(bool expressive);
SpringTokens springTokens(bool expressive, const QString &name);

}
