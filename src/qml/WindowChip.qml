// SPDX-License-Identifier: GPL-3.0-only

import QtQuick
import Sanar.Style

Pressable {
    id: chip

    required property string title
    required property string app
    required property string appId
    required property bool focused
    required property bool minimized

    implicitWidth: 168
    height: 32
    radius: Tokens.cornerSmall
    hoverColor: Qt.alpha(chip.focused ? Theme.onSecondaryContainer : Theme.onSurface, Tokens.hoverOpacity)
    color: focused ? Theme.secondaryContainer : "transparent"
    opacity: minimized ? 0.6 : 1
    activeFocusOnTab: true

    Accessible.role: Accessible.Button
    Accessible.name: title.length > 0 ? title : app
    Accessible.checked: focused
    Accessible.onPressAction: chip.clicked()

    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: "transparent"
        border.width: chip.focused ? 0 : 1
        border.color: Theme.outline
    }

    StateLayer {
        anchors.fill: parent
        radius: parent.radius
        color: chip.focused ? Theme.onSecondaryContainer : Theme.onSurface
        focused: chip.activeFocus
    }

    Item {
        id: badge

        x: 8
        anchors.verticalCenter: parent.verticalCenter
        width: 18
        height: 18

        Icon {
            anchors.centerIn: parent
            visible: chip.focused
            name: "check"
            font.pixelSize: 18
            color: Theme.onSecondaryContainer
        }

        Image {
            id: appImage

            anchors.fill: parent
            visible: !chip.focused && status === Image.Ready
            sourceSize: Qt.size(36, 36)
            source: chip.appId.length > 0 ? "image://appicon/" + chip.appId.toLowerCase() : ""
        }

        Text {
            anchors.centerIn: parent
            visible: !chip.focused && appImage.status !== Image.Ready
            text: chip.app.charAt(0).toUpperCase()
            font.pixelSize: Tokens.labelLarge
            font.weight: Font.Medium
            color: Theme.primary
        }
    }

    Text {
        anchors.left: badge.right
        anchors.leftMargin: 8
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        elide: Text.ElideRight
        text: chip.title.length > 0 ? chip.title : chip.app
        font.pixelSize: Tokens.labelLarge
        font.weight: Font.Medium
        color: chip.focused ? Theme.onSecondaryContainer : Theme.onSurface
    }

    Keys.onReturnPressed: chip.clicked()
    Keys.onSpacePressed: chip.clicked()
}
