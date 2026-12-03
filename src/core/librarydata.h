#pragma once
#include <QHash>
#include <QJsonArray>
#include <QJsonObject>
#include <QVariant>

namespace librarydata {
class Reader {
public:
  QVariant read(const QJsonValue &value) {
    if (value.isString()) return string(value.toString());
    if (value.isArray()) {
      const auto array = value.toArray();
      QVariantList result;
      result.reserve(array.size());
      for (const auto &entry : array) result.append(read(entry));
      return result;
    }
    if (!value.isObject()) return value.toVariant();
    const auto object = value.toObject();
    const auto id = object.value(QLatin1String("id")).toString();
    if (!id.isEmpty()) {
      const auto found = m_objects.constFind(id);
      if (found != m_objects.cend())
        for (const auto &entry : *found)
          if (entry.first == object) return entry.second;
    }
    QVariantMap result;
    for (auto it = object.constBegin(); it != object.constEnd(); ++it)
      result.insert(string(it.key()), read(it.value()));
    if (!id.isEmpty() && m_objects[id].size() < 8)
      m_objects[id].append({object, result});
    return result;
  }
private:
  QString string(const QString &value) {
    const auto found = m_strings.constFind(value);
    if (found != m_strings.cend()) return *found;
    m_strings.insert(value, value);
    return value;
  }
  QHash<QString, QString> m_strings;
  QHash<QString, QList<QPair<QJsonObject, QVariantMap>>> m_objects;
};
inline QVariantMap read(const QJsonObject &object) {
  return Reader().read(object).toMap();
}
}
