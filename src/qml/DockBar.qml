// SPDX-License-Identifier: GPL-3.0-only

import QtQuick
import Sanar.Chalk
import Sanar.Style

Window {
    id: dockBar

    required property SlateClient client
    readonly property bool onWayland: Qt.platform.pluginName === "wayland"

    signal launcherRequested

    width: row.implicitWidth + 24
    height: 80
    color: onWayland ? "transparent" : Theme.surfaceHigh
    title: "Chalk dock"
    visible: false

    function sync() {
        if (dock.count > 0)
            shell.show()
        else
            hide()
    }

    onVisibleChanged: if (visible && !onWayland) shell.roundCorners(height / 2)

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
        radius: height / 2
        color: Theme.surfaceHigh
        border.width: 1
        border.color: Theme.outlineVariant
        visible: dockBar.onWayland
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: 8

        Pressable {
            width: 56
            height: 56
            radius: width / 2
            color: Theme.primary
            hoverColor: Qt.alpha(Theme.onPrimary, Tokens.hoverOpacity)
            activeFocusOnTab: true
            onClicked: dockBar.launcherRequested()

            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Applications")
            Accessible.onPressAction: clicked()

            Icon {
                anchors.centerIn: parent
                name: "grid_view"
                color: Theme.onPrimary
                font.pixelSize: 28
            }
        }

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
