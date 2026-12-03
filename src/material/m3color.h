#pragma once
#include <QColor>
#include <QHash>
#include <QStringList>
#include <QVariantMap>

namespace m3 {

struct Hct {
  double hue = 0;
  double chroma = 0;
  double tone = 0;
};

Hct measure(const QColor &color);
QColor solve(double hue, double chroma, double tone);

struct TonalPalette {
  double hue = 0;
  double chroma = 0;
  QColor tone(double value) const { return solve(hue, chroma, value); }
};

struct Palettes {
  TonalPalette primary, secondary, tertiary, neutral, neutralVariant;
  TonalPalette error{25.0, 84.0};
};

enum class Variant { Neutral, TonalSpot, Vibrant, Expressive, Content };
Variant variantFor(const QString &name);
QStringList variantNames();

Palettes palettesFor(const QColor &source, Variant variant = Variant::TonalSpot);

QVariantMap scheme(const QColor &source, bool dark, Variant variant = Variant::TonalSpot,
                   double contrast = 0);

double toneOf(const QColor &color);

double contrastRatio(const QColor &a, const QColor &b);

}
