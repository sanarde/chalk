// SPDX-License-Identifier: GPL-3.0-only

import QtQuick
import Sanar.Chalk
import Sanar.Style

Window {
    id: dockBar

    required property SlateClient client
    readonly property bool onWayland: Qt.platform.pluginName === "wayland"

    width: row.implicitWidth + 16
    height: 72
    color: onWayland ? "transparent" : Theme.surfaceHigh
    title: "Chalk dock"
    visible: false

    function sync() {
        if (dock.count > 0)
            shell.show()
        else
            hide()
    }

    onVisibleChanged: if (visible && !onWayland) shell.roundCorners(Tokens.cornerExtraLarge)

    AppCatalog {
        id: catalog

        Component.onCompleted: reload()
    }

    Dock {
        id: dock

        catalog: catalog
        windows: dockBar.client.windows
        onCountChanged: Qt.callLater(dockBar.sync)
    }

    PanelShell {
        id: shell

        window: dockBar
        kind: PanelShell.Dock
        margin: 8
    }

    Rectangle {
        anchors.fill: parent
        radius: Tokens.cornerExtraLarge
        color: Theme.surfaceHigh
        visible: dockBar.onWayland
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: 4

        Repeater {
            model: dock

            DockItem {
                required property string appId
                required property var windowId

                onClicked: {
                    if (windowId > 0)
                        dockBar.client.activateWindow(windowId)
                    else
                        catalog.launchApp(appId)
                }
            }
        }
    }
}
