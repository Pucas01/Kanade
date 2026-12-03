#pragma once
#include <QObject>
#include <QString>
#include <QVariantMap>

class OfflineStore : public QObject {
  Q_OBJECT
public:
  explicit OfflineStore(QObject *parent = nullptr);

  static QString keyFor(const QVariantMap &track, const QString &quality);

  bool has(const QString &key) const;
  QString take(const QString &key);
  QString keep(const QString &key, const QString &file);
  void forget(const QString &key);
  void clear();

  qint64 bytes() const;
  int count() const;
  qint64 budget() const { return m_budget; }
  void setBudget(qint64 bytes);
  QString root() const { return m_root; }

private:
  void evict();
  QString m_root;
  qint64 m_budget = 0;
};
