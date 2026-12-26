// SPDX-License-Identifier: GPL-3.0-only

#include <QtTest>

#include "Dock.h"

using namespace Chalk;

class DockTest : public QObject
{
    Q_OBJECT

private slots:
    void normalizesPinnedIds();
    void matchesWindowsToEntries();
    void listsPinnedAppsFirstInConfigOrder();
    void marksRunningAndFocused();
    void appendsRunningAppsThatAreNotPinned();
    void groupsWindowsOfOneApp();
};

static QList<AppEntry> apps()
{
    return {
        {QStringLiteral("org.sanar.Files.desktop"), QStringLiteral("Files"), {}, QStringLiteral("folder"), {}, {}},
        {QStringLiteral("firefox.desktop"), QStringLiteral("Firefox"), {}, QStringLiteral("firefox"), {}, {}},
        {QStringLiteral("kitty.desktop"), QStringLiteral("Kitty"), {}, QStringLiteral("kitty"), {}, {}},
    };
}

void DockTest::normalizesPinnedIds()
{
    const QStringList out = Dock::normalizedPinned({QStringLiteral(" kitty "), QStringLiteral("kitty.desktop"),
                                                    QStringLiteral(""), QStringLiteral("firefox")});
    QCOMPARE(out, (QStringList{QStringLiteral("kitty.desktop"), QStringLiteral("firefox.desktop")}));
}

void DockTest::matchesWindowsToEntries()
{
    const AppEntry files = apps().at(0);
    QVERIFY(Dock::matches(files, QStringLiteral("org.sanar.Files")));
    QVERIFY(Dock::matches(files, QStringLiteral("files")));
    QVERIFY(!Dock::matches(files, QStringLiteral("firefox")));
    QVERIFY(!Dock::matches(files, QString()));
}

void DockTest::listsPinnedAppsFirstInConfigOrder()
{
    const QList<DockItem> items = Dock::compose({QStringLiteral("kitty.desktop"), QStringLiteral("missing.desktop"),
                                                 QStringLiteral("firefox.desktop")},
                                                apps(), {});
    QCOMPARE(items.size(), 2);
    QCOMPARE(items.at(0).id, QStringLiteral("kitty.desktop"));
    QCOMPARE(items.at(1).id, QStringLiteral("firefox.desktop"));
    QVERIFY(!items.at(0).running);
}

void DockTest::marksRunningAndFocused()
{
    const QList<DockItem> items = Dock::compose({QStringLiteral("kitty.desktop"), QStringLiteral("firefox.desktop")},
                                                apps(), {{7, QStringLiteral("firefox"), true}});
    QVERIFY(!items.at(0).running);
    QVERIFY(items.at(1).running);
    QVERIFY(items.at(1).focused);
    QCOMPARE(items.at(1).window, quint64(7));
}

void DockTest::appendsRunningAppsThatAreNotPinned()
{
    const QList<DockItem> items = Dock::compose({QStringLiteral("kitty.desktop")}, apps(),
                                                {{3, QStringLiteral("org.sanar.Files"), false},
                                                 {4, QStringLiteral("unknown-app"), false}});
    QCOMPARE(items.size(), 3);
    QCOMPARE(items.at(1).name, QStringLiteral("Files"));
    QCOMPARE(items.at(2).name, QStringLiteral("unknown-app"));
    QCOMPARE(items.at(2).window, quint64(4));
}

void DockTest::groupsWindowsOfOneApp()
{
    const QList<DockItem> items = Dock::compose({}, apps(),
                                                {{1, QStringLiteral("kitty"), false},
                                                 {2, QStringLiteral("kitty"), true}});
    QCOMPARE(items.size(), 1);
    QCOMPARE(items.at(0).window, quint64(2));
    QVERIFY(items.at(0).focused);
}

QTEST_APPLESS_MAIN(DockTest)

#include "DockTest.moc"
