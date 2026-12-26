// SPDX-License-Identifier: GPL-3.0-only

#pragma once

#include <QAbstractListModel>
#include <QList>
#include <QPointer>
#include <QString>
#include <QStringList>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

#include "AppCatalog.h"

namespace Chalk {

struct DockItem
{
    QString id;
    QString name;
    QString icon;
    bool running = false;
    bool focused = false;
    quint64 window = 0;

    bool operator==(const DockItem &other) const = default;
};

struct DockWindow
{
    quint64 id = 0;
    QString appId;
    bool focused = false;
};

class Dock : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(AppCatalog *catalog READ catalog WRITE setCatalog NOTIFY catalogChanged FINAL)
    Q_PROPERTY(QVariantList windows READ windows WRITE setWindows NOTIFY windowsChanged FINAL)
    Q_PROPERTY(int count READ rowCount NOTIFY countChanged FINAL)

public:
    enum Role { IdRole = Qt::UserRole + 1, NameRole, IconRole, RunningRole, FocusedRole, WindowRole };

    explicit Dock(QObject *parent = nullptr);

    int rowCount(const QModelIndex &parent = {}) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    AppCatalog *catalog() const;
    void setCatalog(AppCatalog *catalog);
    QVariantList windows() const;
    void setWindows(const QVariantList &windows);

    static QStringList normalizedPinned(const QStringList &pinned);
    static bool matches(const AppEntry &entry, const QString &appId);
    static QList<DockItem> compose(const QStringList &pinned, const QList<AppEntry> &apps,
                                   const QList<DockWindow> &windows);

signals:
    void catalogChanged();
    void windowsChanged();
    void countChanged();

private:
    void rebuild();

    QPointer<AppCatalog> m_catalog;
    QVariantList m_windows;
    QStringList m_pinned;
    QList<DockItem> m_items;
};

}
