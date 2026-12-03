#pragma once
#include <QRegularExpression>
#include <QUrl>

namespace artworkurl {

inline QString videoId(const QUrl &url) {
  static const QRegularExpression host("^i\\d?\\.ytimg\\.com$");
  static const QRegularExpression frame("^/vi(?:_webp)?/([A-Za-z0-9_-]{11})/[^/]+$");
  if (url.scheme() != "https" || !host.match(url.host()).hasMatch()) return {};
  const auto match = frame.match(url.path());
  return match.hasMatch() ? match.captured(1) : QString();
}

inline bool plainHttps(const QUrl &url) {
  return url.scheme() == "https" && !url.hasQuery() && !url.hasFragment() && url.userInfo().isEmpty();
}

inline QUrl forDesktop(const QUrl &url) {
  return url.isLocalFile() ? QUrl::fromLocalFile(url.toLocalFile()) : url;
}

inline bool isAppleCover(const QUrl &url) {
  static const QRegularExpression host("^is\\d+-ssl\\.mzstatic\\.com$");
  static const QRegularExpression size("/\\d+x\\d+bb\\.(?:jpg|png|webp)$");
  return plainHttps(url) && host.match(url.host()).hasMatch() && size.match(url.path()).hasMatch();
}

inline bool isArchiveCover(const QUrl &url) {
  static const QRegularExpression path("^/release-group/[0-9a-f-]{36}/front$");
  return plainHttps(url) && url.host() == "coverartarchive.org" && path.match(url.path()).hasMatch();
}

inline bool isAlbumCover(const QUrl &url) { return isAppleCover(url) || isArchiveCover(url); }

inline QUrl sized(const QUrl &source, int pixels) {
  QUrl url = source;
  auto path = url.path();
  const auto host = url.host();
  const auto grow = [&](const QRegularExpressionMatch &match) {
    return qMin(1600, qMax(qMax(match.captured(1).toInt(), match.captured(2).toInt()), pixels));
  };
  if (host == "lh3.googleusercontent.com" || host == "lh3.ggpht.com" || host == "yt3.googleusercontent.com" || host == "yt3.ggpht.com") {
    static const QRegularExpression dimensions("=w(\\d+)-h(\\d+)");
    const auto match = dimensions.match(path);
    if (match.hasMatch()) {
      path.replace(match.capturedStart(), match.capturedLength(), QString("=w%1-h%1").arg(grow(match)));
      url.setPath(path);
    }
  } else if (isAppleCover(url)) {
    static const QRegularExpression dimensions("/(\\d+)x(\\d+)bb\\.");
    const auto match = dimensions.match(path);
    path.replace(match.capturedStart(), match.capturedLength(), QString("/%1x%1bb.").arg(grow(match)));
    url.setPath(path);
  } else if (isArchiveCover(url)) {
    if (pixels <= 1200)
      url.setPath(path + (pixels <= 250 ? "-250" : pixels <= 500 ? "-500" : "-1200"));
  } else if (const auto id = videoId(url); !id.isEmpty() && pixels > 240) {
    url = QUrl("https://i.ytimg.com/vi/" + id + "/maxresdefault.jpg");
  }
  return url;
}

}
