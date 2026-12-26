// SPDX-License-Identifier: GPL-3.0-only

import QtQuick
import Sanar.Chalk
import Sanar.Style

PopupWindow {
    id: popup

    required property QuickSettings settings
    required property NotificationStore notifications
    property date now: new Date()

    alignRight: true
    contentHeight: content.implicitHeight + 32
    onShownChanged: settings.watching = shown
    onOpening: settings.refresh()

    function volumeIcon() {
        if (settings.muted || settings.volume === 0)
            return "volume_off"
        return settings.volume < 0.5 ? "volume_down" : "volume_up"
    }

    Timer {
        interval: 1000
        running: popup.shown
        repeat: true
        triggeredOnStart: true
        onTriggered: popup.now = new Date()
    }

    Column {
        id: content

        x: 16
        y: 16
        width: parent.width - 32
        spacing: 12

        Item {
            width: parent.width
            height: 56

            Column {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    text: Qt.formatTime(popup.now, "HH:mm")
                    font: Type.headline
                    color: Theme.onSurface
                }

                Text {
                    text: Qt.locale().toString(popup.now, "ddd, d MMM")
                    font: Type.body
                    color: Theme.onSurfaceVariant
                }
            }

            Rectangle {
                visible: popup.settings.batteryPercent >= 0
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: batteryRow.implicitWidth + 24
                height: 32
                radius: 16
                color: Theme.secondaryContainer

                Row {
                    id: batteryRow

                    anchors.centerIn: parent
                    spacing: 6

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "battery_full"
                        filled: popup.settings.batteryCharging
                        color: Theme.onSecondaryContainer
                        font.pixelSize: 20
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: popup.settings.batteryPercent + "%"
                        font: Type.label
                        color: Theme.onSecondaryContainer
                    }
                }
            }
        }

        Slider {
            width: parent.width
            visible: popup.settings.brightnessAvailable
            icon: "brightness_medium"
            label: qsTr("Brightness")
            value: popup.settings.brightness
            onMoved: value => popup.settings.setBrightness(value)
        }

        Slider {
            width: parent.width
            visible: popup.settings.audioAvailable
            icon: popup.volumeIcon()
            label: qsTr("Volume")
            value: popup.settings.volume
            onMoved: value => popup.settings.setVolume(value)
        }

        Row {
            spacing: 8

            QuickTile {
                width: content.width - 72
                visible: popup.settings.wifiAvailable
                icon: popup.settings.wifiEnabled ? "wifi" : "wifi_off"
                title: qsTr("Wi-Fi")
                subtitle: !popup.settings.wifiEnabled ? qsTr("Off")
                    : (popup.settings.wifiName || qsTr("Not connected"))
                checked: popup.settings.wifiEnabled
                onClicked: popup.settings.setWifiEnabled(!popup.settings.wifiEnabled)
            }

            QuickTile {
                compact: true
                visible: popup.settings.audioAvailable
                icon: popup.settings.muted ? "volume_off" : "volume_up"
                title: qsTr("Sound")
                checked: !popup.settings.muted
                onClicked: popup.settings.toggleMute()
            }
        }

        Row {
            spacing: 8

            QuickTile {
                compact: true
                icon: popup.notifications.doNotDisturb ? "notifications_off" : "notifications"
                title: qsTr("Do not disturb")
                checked: popup.notifications.doNotDisturb
                onClicked: popup.notifications.doNotDisturb = !popup.notifications.doNotDisturb
            }

            QuickTile {
                width: content.width - 72
                icon: Theme.dark ? "dark_mode" : "light_mode"
                title: qsTr("Dark theme")
                subtitle: Theme.dark ? qsTr("On") : qsTr("Off")
                checked: Theme.dark
                onClicked: Theme.mode = Theme.dark ? Theme.Light : Theme.Dark
            }
        }
    }
}
