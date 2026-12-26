// SPDX-License-Identifier: GPL-3.0-only

import QtQuick
import Sanar.Style

Pressable {
    id: tile

    property string icon
    property string title
    property string subtitle
    property bool checked: false
    property bool compact: false
    property bool informational: false
    readonly property color contentColor: checked ? Theme.onPrimary : Theme.onSurface

    implicitWidth: compact ? 64 : 156
    implicitHeight: 64
    radius: height / 2
    hoverColor: Qt.alpha(contentColor, Tokens.hoverOpacity)
    color: checked ? Theme.primary : Theme.surfaceHighest
    activeFocusOnTab: !informational
    enabled: !informational
    opacity: 1

    Accessible.role: Accessible.CheckBox
    Accessible.name: title
    Accessible.checked: checked
    Accessible.onToggleAction: tile.clicked()
    Accessible.onPressAction: tile.clicked()

    StateLayer {
        anchors.fill: parent
        radius: parent.radius
        color: tile.contentColor
        focused: tile.activeFocus
    }

    Icon {
        id: glyph

        x: tile.compact ? (tile.width - width) / 2 : 16
        anchors.verticalCenter: parent.verticalCenter
        name: tile.icon
        filled: tile.checked
        color: tile.checked ? Theme.onPrimary : Theme.onSurfaceVariant
        font.pixelSize: 24
    }

    Column {
        visible: !tile.compact
        anchors.left: glyph.right
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: tile.title
            font.pixelSize: Tokens.labelLarge
            font.weight: Font.Medium
            color: tile.contentColor
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: tile.subtitle
            font.pixelSize: Tokens.labelMedium
            color: tile.checked ? Theme.onPrimary : Theme.onSurfaceVariant
        }
    }

    Keys.onReturnPressed: tile.clicked()
    Keys.onSpacePressed: tile.clicked()
}
