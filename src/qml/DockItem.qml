// SPDX-License-Identifier: GPL-3.0-only

import QtQuick
import Sanar.Style

Pressable {
    id: item

    required property string name
    required property string icon
    required property bool running
    required property bool focused

    implicitWidth: 56
    implicitHeight: 56
    radius: width / 2
    color: focused ? Theme.primaryContainer : Theme.surfaceHighest
    hoverColor: Qt.alpha(focused ? Theme.onPrimaryContainer : Theme.onSurface, Tokens.hoverOpacity)
    activeFocusOnTab: true

    Accessible.role: Accessible.Button
    Accessible.name: name
    Accessible.onPressAction: item.clicked()

    StateLayer {
        anchors.fill: parent
        radius: parent.radius
        color: item.focused ? Theme.onPrimaryContainer : Theme.onSurface
        focused: item.activeFocus
    }

    Image {
        id: glyph

        anchors.centerIn: parent
        width: 32
        height: 32
        sourceSize: Qt.size(64, 64)
        fillMode: Image.PreserveAspectFit
        source: item.icon.length > 0 ? "image://appicon/" + item.icon : ""
        visible: status === Image.Ready
    }

    Text {
        anchors.centerIn: parent
        visible: !glyph.visible
        text: item.name.length > 0 ? item.name.charAt(0).toUpperCase() : ""
        font: Type.title
        color: item.focused ? Theme.onPrimaryContainer : Theme.onSurfaceVariant
    }

    Rectangle {
        visible: item.running
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 5
        width: item.focused ? 16 : 6
        height: 4
        radius: 2
        color: item.focused ? Theme.onPrimaryContainer : Theme.primary

        Behavior on width {
            NumberAnimation {
                duration: Tokens.exitDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Tokens.emphasizedDecelerate
            }
        }
    }
}
