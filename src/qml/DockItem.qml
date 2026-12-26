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
    color: focused ? Theme.secondaryContainer : "transparent"
    hoverColor: Qt.alpha(focused ? Theme.onSecondaryContainer : Theme.onSurface, Tokens.hoverOpacity)
    activeFocusOnTab: true

    Accessible.role: Accessible.Button
    Accessible.name: name
    Accessible.onPressAction: item.clicked()

    StateLayer {
        anchors.fill: parent
        radius: parent.radius
        color: item.focused ? Theme.onSecondaryContainer : Theme.onSurface
        focused: item.activeFocus
    }

    Image {
        id: glyph

        anchors.centerIn: parent
        width: 36
        height: 36
        sourceSize: Qt.size(72, 72)
        fillMode: Image.PreserveAspectFit
        source: item.icon.length > 0 ? "image://appicon/" + item.icon : ""
        visible: status === Image.Ready
    }

    Text {
        anchors.centerIn: parent
        visible: !glyph.visible
        text: item.name.length > 0 ? item.name.charAt(0).toUpperCase() : ""
        font: Type.title
        color: item.focused ? Theme.onSecondaryContainer : Theme.onSurfaceVariant
    }

    Rectangle {
        visible: item.running
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 4
        width: item.focused ? 16 : 6
        height: 4
        radius: 2
        color: Theme.primary

        Behavior on width {
            NumberAnimation {
                duration: Tokens.exitDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Tokens.emphasizedDecelerate
            }
        }
    }
}
