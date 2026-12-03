#include "core/backend.h"
#include "core/rowselection.h"
#include "app/desktoptheme.h"
#include "core/freedmemory.h"
#include "app/mpris.h"
#include "artwork/roundedart.h"
#include "artwork/motionbackdrop.h"
#include "app/windowresources.h"
#include <QDir>
#include <QCache>
#include <QMutex>
#include <QMutexLocker>
#include <QFile>
#include <QFontDatabase>
#include <QGuiApplication>
#include <QLocalServer>
#include <QLocalSocket>
#include <QNetworkAccessManager>
#include <QNetworkDiskCache>
#include <QPainter>
#include <QQmlApplicationEngine>
#include <QQmlComponent>
#include <QQmlContext>
#include <QQmlNetworkAccessManagerFactory>
#include <QQuickImageProvider>
#include <QQuickPaintedItem>
#include <QEventLoop>
#include <QAbstractAnimation>
#include <QtMath>
#include <QQuickStyle>
#include <QQuickWindow>
#include <QStandardPaths>
#include <QSvgRenderer>
#include <QTimer>
#include <unistd.h>
#include <cstdio>
#include <algorithm>
#include <functional>
#include <optional>

class Symbols : public QQuickImageProvider {
public:
  Symbols() : QQuickImageProvider(QQuickImageProvider::Image) {}
  QImage requestImage(const QString &id, QSize *size,
                      const QSize &requested) override {
    auto parts = id.split('/');
    QString name = parts.value(0);
    if (name.contains(".."))
      return {};
    QSize s = !requested.isEmpty() ? requested : QSize(24, 24);
    s = s.boundedTo(QSize(256, 256));
    const int points = parts.value(1).toInt();
    if (points > 0 && points <= 22) name += "_20";
    else if (points > 32) name += "_40";
    QMutexLocker lock(&m_mutex);
    const QString key=name+":"+QString::number(s.width())+"x"+QString::number(s.height());
    QImage img;
    if (const auto mask=m_masks.object(key)) img=*mask;
    else {
      QFile f(":/assets/icons/" + name + ".svg");
      if (!f.open(QIODevice::ReadOnly)) {
        f.setFileName(":/assets/icons/" + parts.value(0) + ".svg");
        if (!f.open(QIODevice::ReadOnly)) return {};
      }
      QSvgRenderer svg(f.readAll());
      img=QImage(s,QImage::Format_ARGB32_Premultiplied);
      img.fill(Qt::transparent);
      QPainter painter(&img);svg.render(&painter);painter.end();
      m_masks.insert(key,new QImage(img),int(img.sizeInBytes()));
    }
    QPainter p(&img);
    p.setCompositionMode(QPainter::CompositionMode_SourceIn);
    p.fillRect(img.rect(), QColor("#" + parts.value(2, "ffffff")));
    p.end();
    if (size)
      *size = s;
    return img;
  }
private:
  QCache<QString,QImage> m_masks{512*1024};
  QMutex m_mutex;
};
static void migrateLegacyData() {
  for (auto location : {QStandardPaths::GenericConfigLocation, QStandardPaths::GenericDataLocation, QStandardPaths::GenericCacheLocation}) {
    const QString base = QStandardPaths::writableLocation(location);
    const QString legacy = base + "/Sung", current = base + "/Kanade";
    if (!QFileInfo(legacy).isDir() || QFileInfo::exists(current))
      continue;
    if (QDir().rename(legacy, current) && location == QStandardPaths::GenericConfigLocation && QFile::exists(current + "/sung.conf"))
      QFile::rename(current + "/sung.conf", current + "/kanade.conf");
  }
}
int main(int argc, char **argv) {
  if (!qEnvironmentVariableIsSet("QT_FFMPEG_DECODING_HW_DEVICE_TYPES"))
    qputenv("QT_FFMPEG_DECODING_HW_DEVICE_TYPES", ",");
  if (!qEnvironmentVariableIsSet("QT_FFMPEG_ENCODING_HW_DEVICE_TYPES"))
    qputenv("QT_FFMPEG_ENCODING_HW_DEVICE_TYPES", ",");
  if (!qEnvironmentVariableIsSet("QSG_ATLAS_WIDTH"))
    qputenv("QSG_ATLAS_WIDTH", "1024");
  if (!qEnvironmentVariableIsSet("QSG_ATLAS_HEIGHT"))
    qputenv("QSG_ATLAS_HEIGHT", "1024");
  QGuiApplication app(argc, argv);
  app.setApplicationName("kanade");
  app.setApplicationDisplayName("Kanade");
  app.setOrganizationName("Kanade");
  app.setApplicationVersion("0.12.0");
  app.setDesktopFileName(qEnvironmentVariable("FLATPAK_ID", "kanade"));
  migrateLegacyData();
  const auto args = app.arguments();
  if (args.contains("--version")) {
    fprintf(stdout, "Kanade 0.12.0\n");
    return 0;
  }
  QLocalSocket peer;
  peer.connectToServer("kanade-" + QString::number(getuid()));
  if (!args.contains("--isolated") && peer.waitForConnected(120)) {
    peer.write(args.size() > 1 ? args.last().toUtf8() : QByteArray("raise"));
    peer.flush();
    peer.waitForBytesWritten(150);
    return 0;
  }
  QLocalServer server;
  if (!args.contains("--isolated")) {
    QLocalServer::removeServer("kanade-" + QString::number(getuid()));
    server.setSocketOptions(QLocalServer::UserAccessOption);
    server.listen("kanade-" + QString::number(getuid()));
  }
  QQuickStyle::setStyle("Basic");
  QFont font(QFontDatabase::families().contains("Google Sans Flex")
                 ? "Google Sans Flex"
                 : "Noto Sans");
  font.setPixelSize(14);
  app.setFont(font);
  qmlRegisterType<RowSelection>("Kanade.Native", 1, 0, "RowSelection");
  qmlRegisterType<RoundedArt>("Kanade.Native", 1, 0, "RoundedArt");
  qmlRegisterType<MotionBackdrop>("Kanade.Native", 1, 0, "MotionBackdrop");
  MotionArtwork motionArtwork;
  qmlRegisterUncreatableType<MotionArtwork>("Kanade.Native",1,0,"MotionArtwork","Shared current artwork");
  std::optional<Backend> backendStorage;
  DesktopTheme desktopTheme;
  WindowResources windowResources;
  QQmlApplicationEngine engine;
  QQmlComponent interfaceTypes(&engine, QUrl("qrc:/qml/Main.qml"), QQmlComponent::Asynchronous);
  Backend &backend = backendStorage.emplace();
  if (args.contains("--isolated")) backend.setOnboarded(true);
  RoundedArt::resolveVideoFrame=[&backend](const QUrl &frame){return backend.albumCoverFor(frame);};
  QObject::connect(&backend,&Backend::videoCoversChanged,&app,[]{RoundedArt::refreshFrames();});
  QObject::connect(&backend,&Backend::artworkCacheCleared,&app,[]{RoundedArt::clearCaches();});
  bool exposeMpris = !args.contains("--isolated");
  if (exposeMpris) registerMpris(&backend);
  engine.rootContext()->setContextProperty("windowResources", &windowResources);
  engine.addImageProvider("symbols", new Symbols);
  engine.rootContext()->setContextProperty("app", &backend);
  engine.rootContext()->setContextProperty("motionArtwork", &motionArtwork);
  engine.rootContext()->setContextProperty("desktopTheme", &desktopTheme);
  QObject::connect(
      &engine, &QQmlApplicationEngine::objectCreationFailed, &app,
      [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
  engine.load(QUrl("qrc:/qml/Main.qml"));
  if (engine.rootObjects().isEmpty())
    return 1;
  auto window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
  QMetaObject::Connection startupSettled;
  startupSettled = QObject::connect(window, &QQuickWindow::frameSwapped, &app, [&startupSettled] {
    QObject::disconnect(startupSettled);
    returnFreedMemory();
  }, Qt::QueuedConnection);
  QObject::connect(&app, &QGuiApplication::applicationStateChanged, &app, [](Qt::ApplicationState state) {
    if (state != Qt::ApplicationActive)
      returnFreedMemory();
  });
  QObject::connect(&backend, &Backend::raiseRequested, window, [window] {
    QMetaObject::invokeMethod(window,"restorePlayer");
    window->raise();
    window->requestActivate();
  });
  if(args.contains("--mini"))QTimer::singleShot(0,window,[window]{QMetaObject::invokeMethod(window,"openMiniPlayer");});
  QObject::connect(&server, &QLocalServer::newConnection, &app, [&] {
    auto socket = server.nextPendingConnection();
    QObject::connect(socket, &QLocalSocket::readyRead, &backend, [&, socket] {
      auto v = QString::fromUtf8(socket->readAll());
      if (v.startsWith("https://"))
        backend.openLink(v);
      if(v=="--mini")QMetaObject::invokeMethod(window,"openMiniPlayer");
      else emit backend.raiseRequested();
      socket->disconnectFromServer();
    });
    QObject::connect(socket, &QLocalSocket::disconnected, socket,
                     &QObject::deleteLater);
  });
  if (args.contains("--smoke-local")) {
    const int i = args.indexOf("--smoke-local");
    if (i + 1 < args.size())
      backend.localTestSource(QUrl::fromLocalFile(args[i + 1]));
    QTimer::singleShot(4000, &app, [&] {
      bool ok = backend.playing() && backend.position() > 500;
      qInfo() << "LOCAL_PLAYBACK" << ok << backend.position();
      app.exit(ok ? 0 : 2);
    });
  } else if (args.contains("--smoke-stream")) {
    backend.setVolume(0.08);
    backend.playItem({{"id", "0_M2JX-Olv8"},
                      {"videoId", "0_M2JX-Olv8"},
                      {"kind", "song"},
                      {"title", "Feather"},
                      {"artist", "Nujabes"}});
    auto timer = new QTimer(&app);
    timer->setInterval(1000);
    QObject::connect(timer, &QTimer::timeout, &app, [&] {
      if (backend.position() > 3000) {
        fprintf(stdout, "STREAM_PLAYBACK %d %lld\n", backend.playing(),
                static_cast<long long>(backend.position()));
        fflush(stdout);
        app.exit(backend.playing() ? 0 : 2);
      }
    });
    timer->start();
    QTimer::singleShot(85000, &app, [&] {
      qInfo() << "STREAM_FAILED" << backend.error();
      app.exit(2);
    });
  } else if (!args.contains("--offline")) {
    bool linked = false;
    for (const auto &a : args)
      if (a.startsWith("https://")) {
        backend.openLink(a);
        linked = true;
        break;
      }
    if (!linked)
      QTimer::singleShot(0, &backend, &Backend::openStartPage);
  }
  if (args.contains("--screenshot")) {
    const int i = args.indexOf("--screenshot");
    const auto path = args.value(i + 1);
    QTimer::singleShot(2500, &app,
                       [window, path] { window->grabWindow().save(path); });
    QTimer::singleShot(3000, &app, &QCoreApplication::quit);
  }
  return app.exec();
}
