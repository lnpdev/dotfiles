import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components

Overlay {
    id: win

    property bool historyOpen: false
    property bool calendarOpen: false

    open: Panels.controlCenterOpen && Panels.isScreen(modelData)
    panelWidth: 300
    panelX: width - panelWidth - Theme.gap
    panelY: Panels.topInset
    WlrLayershell.namespace: "qs-controlcenter"

    onOpenChanged: {
        if (open) {
            Brightness.refresh(false);
            calendar.reset();
            historyOpen = Panels.showHistory;
            calendarOpen = false;
            content.forceActiveFocus();
        }
    }

    Item {
        width: parent.width
        height: content.implicitHeight + 20

        ColumnLayout {
            id: content

            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            anchors.topMargin: 10
            anchors.bottomMargin: 10
            spacing: 8

            // Time and battery
            RowLayout {
                Layout.fillWidth: true

                Label {
                    Layout.fillWidth: true
                    text: Time.time
                    font.pixelSize: 20
                    font.weight: Font.DemiBold
                }
                Label {
                    text: Time.longDate
                    color: Theme.textMuted
                }
            }

            InfoRow {
                Layout.fillWidth: true
                visible: Battery.available
                interactive: false
                label: "Battery " + Math.round(Battery.percentage * 100) + "%"
                labelColor: Battery.low ? Theme.danger : Theme.textMuted
                value: Battery.status
                valueColor: Battery.charging ? Theme.sage : Theme.textMuted
            }

            Divider {}

            ValueSlider {
                Layout.fillWidth: true
                label: Audio.muted ? "Muted" : "Sound"
                value: Audio.muted ? 0 : Audio.volume
                onMoved: v => Audio.setVolume(v)
                onLabelClicked: Audio.toggleMute()
            }

            ValueSlider {
                Layout.fillWidth: true
                visible: Brightness.available
                label: "Light"
                value: Brightness.value
                onMoved: v => Brightness.set(v)
            }

            Divider {}

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                InfoRow {
                    Layout.fillWidth: true
                    label: "Wi-Fi"
                    value: Network.wifiEnabled ? (Network.activeWifi?.name ?? "not connected") : "off"
                    valueColor: Network.activeWifi ? Theme.text : Theme.textFaint
                    onClicked: Network.setWifi(!Network.wifiEnabled)
                }
                InfoRow {
                    Layout.fillWidth: true
                    label: "Microphone"
                    value: Audio.micMuted ? "muted" : "on"
                    valueColor: Audio.micMuted ? Theme.textFaint : Theme.text
                    onClicked: Audio.toggleMic()
                }
                InfoRow {
                    Layout.fillWidth: true
                    label: "Do not disturb"
                    value: Notifications.dnd ? "on" : "off"
                    valueColor: Notifications.dnd ? Theme.accent : Theme.textFaint
                    onClicked: Notifications.toggleDnd()
                }
                InfoRow {
                    Layout.fillWidth: true
                    interactive: false
                    label: "Memory"
                    value: Memory.label
                    valueColor: Memory.high ? Theme.danger : Theme.text
                }
            }

            Divider {}

            InfoRow {
                Layout.fillWidth: true
                label: "Notifications"
                labelColor: Theme.text
                value: Notifications.count + (win.historyOpen ? "  -" : "  +")
                valueColor: Notifications.count > 0 ? Theme.accent : Theme.textFaint
                onClicked: win.historyOpen = !win.historyOpen
            }

            Label {
                visible: win.historyOpen && Notifications.count === 0
                text: "Nothing new"
                color: Theme.textFaint
            }

            Flickable {
                visible: win.historyOpen && Notifications.count > 0
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(list.implicitHeight, 320)
                contentHeight: list.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: list
                    width: parent.width
                    spacing: 6

                    Repeater {
                        model: Notifications.history

                        delegate: NotificationCard {
                            required property var modelData
                            width: list.width
                            notif: modelData
                        }
                    }
                }
            }

            InfoRow {
                visible: win.historyOpen && Notifications.count > 0
                Layout.fillWidth: true
                label: "Clear all"
                onClicked: Notifications.clear()
            }

            Divider {}

            InfoRow {
                Layout.fillWidth: true
                label: "Calendar"
                labelColor: Theme.text
                value: win.calendarOpen ? "-" : "+"
                valueColor: Theme.textFaint
                onClicked: win.calendarOpen = !win.calendarOpen
            }

            Calendar {
                id: calendar
                visible: win.calendarOpen
                Layout.fillWidth: true
            }

            Divider {}

            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: -8
                Layout.rightMargin: -8
                spacing: 0

                PowerButton {
                    Layout.fillWidth: true
                    label: "Lock"
                    command: ["hyprlock"]
                }
                PowerButton {
                    Layout.fillWidth: true
                    label: "Sleep"
                    command: ["systemctl", "suspend"]
                }
                PowerButton {
                    Layout.fillWidth: true
                    label: "Restart"
                    command: ["systemctl", "reboot"]
                    confirm: true
                }
                PowerButton {
                    Layout.fillWidth: true
                    label: "Shut down"
                    command: ["systemctl", "poweroff"]
                    confirm: true
                }
            }
        }
    }
}
