// SPDX-License-Identifier: GPL-3.0-only

#include "Dock.h"

#include <QSettings>
#include <QStandardPaths>
#include <QVariantMap>

namespace Chalk {

namespace {

const QString DesktopSuffix = QStringLiteral(".desktop");

QString baseName(const QString &id)
{
    return id.endsWith(DesktopSuffix) ? id.chopped(DesktopSuffix.size()) : id;
}

}

Dock::Dock(QObject *parent)
    : QAbstractListModel(parent)
{
    const QString path = QStandardPaths::writableLocation(QStandardPaths::ConfigLocation)
        + QStringLiteral("/chalk/dock.conf");
    QSettings settings(path, QSettings::IniFormat);
    m_pinned = normalizedPinned(settings.value(QStringLiteral("Dock/pinned")).toStringList());
}

int Dock::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : static_cast<int>(m_items.size());
}

QVariant Dock::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() >= m_items.size())
        return {};
    const DockItem &item = m_items.at(index.row());
    switch (role) {
    case IdRole: return item.id;
    case NameRole: return item.name;
    case IconRole: return item.icon;
    case RunningRole: return item.running;
    case FocusedRole: return item.focused;
    case WindowRole: return item.window;
    default: return {};
    }
}

QHash<int, QByteArray> Dock::roleNames() const
{
    return {
        {IdRole, "appId"},
        {NameRole, "name"},
        {IconRole, "icon"},
        {RunningRole, "running"},
        {FocusedRole, "focused"},
        {WindowRole, "windowId"},
    };
}

AppCatalog *Dock::catalog() const
{
    return m_catalog;
}

void Dock::setCatalog(AppCatalog *catalog)
{
    if (m_catalog == catalog)
        return;
    if (m_catalog)
        disconnect(m_catalog, nullptr, this, nullptr);
    m_catalog = catalog;
    if (m_catalog)
        connect(m_catalog, &AppCatalog::totalChanged, this, &Dock::rebuild);
    emit catalogChanged();
    rebuild();
}

QVariantList Dock::windows() const
{
    return m_windows;
}

void Dock::setWindows(const QVariantList &windows)
{
    m_windows = windows;
    emit windowsChanged();
    rebuild();
}

QStringList Dock::normalizedPinned(const QStringList &pinned)
{
    QStringList out;
    for (const QString &raw : pinned) {
        const QString id = raw.trimmed();
        if (id.isEmpty())
            continue;
        const QString full = baseName(id) + DesktopSuffix;
        if (!out.contains(full))
            out.append(full);
    }
    return out;
}

bool Dock::matches(const AppEntry &entry, const QString &appId)
{
    if (appId.isEmpty())
        return false;
    const QString base = baseName(entry.id);
    return base.compare(appId, Qt::CaseInsensitive) == 0
        || base.section(QLatin1Char('.'), -1).compare(appId, Qt::CaseInsensitive) == 0;
}

QList<DockItem> Dock::compose(const QStringList &pinned, const QList<AppEntry> &apps,
                              const QList<DockWindow> &windows)
{
    auto fill = [&windows](DockItem &item, const AppEntry &entry) {
        for (const DockWindow &window : windows) {
            if (!matches(entry, window.appId))
                continue;
            item.running = true;
            if (item.window == 0 || window.focused)
                item.window = window.id;
            item.focused = item.focused || window.focused;
        }
    };

    QList<DockItem> items;
    QList<AppEntry> shown;
    for (const QString &id : pinned) {
        for (const AppEntry &entry : apps) {
            if (entry.id != id)
                continue;
            DockItem item{entry.id, entry.name, entry.icon};
            fill(item, entry);
            items.append(item);
            shown.append(entry);
            break;
        }
    }

    for (const DockWindow &window : windows) {
        bool owned = false;
        for (const AppEntry &entry : shown)
            owned = owned || matches(entry, window.appId);
        if (owned)
            continue;

        AppEntry entry{window.appId, window.appId, {}, window.appId, {}, {}};
        for (const AppEntry &candidate : apps) {
            if (matches(candidate, window.appId)) {
                entry = candidate;
                break;
            }
        }
        DockItem item{entry.id, entry.name, entry.icon};
        fill(item, entry);
        items.append(item);
        shown.append(entry);
    }
    return items;
}

void Dock::rebuild()
{
    QList<DockWindow> windows;
    for (const QVariant &value : std::as_const(m_windows)) {
        const QVariantMap map = value.toMap();
        windows.append({map.value(QStringLiteral("id")).toULongLong(), map.value(QStringLiteral("appId")).toString(),
                        map.value(QStringLiteral("focused")).toBool()});
    }
    const QList<DockItem> next = compose(m_pinned, m_catalog ? m_catalog->entries() : QList<AppEntry>{}, windows);
    if (next == m_items)
        return;
    const int before = static_cast<int>(m_items.size());
    beginResetModel();
    m_items = next;
    endResetModel();
    if (before != m_items.size())
        emit countChanged();
}

}
