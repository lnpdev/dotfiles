import QtQuick
import qs.theme
import qs.services
import qs.components

// Network and battery, plus whatever needs attention. Opens the control center.
Rectangle {
    id: root

    property string screenName

    implicitWidth: row.implicitWidth + 20
    color: Panels.controlCenterOpen || mouse.containsMouse ? Theme.surface2 : "transparent"

    Behavior on color {
        ColorAnimation {
            duration: Theme.animFast
        }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 14

        Label {
            visible: Notifications.dnd || Notifications.count > 0
            text: Notifications.dnd ? "dnd" : Notifications.count + " new"
            color: Notifications.dnd ? Theme.textFaint : Theme.accent
        }

        Label {
            visible: Memory.high
            text: "mem " + Math.round(Memory.ratio * 100) + "%"
            color: Theme.danger
        }

        Label {
            visible: Audio.muted
            text: "muted"
            color: Theme.textFaint
        }

        Label {
            text: {
                if (Network.wiredConnected)
                    return "eth";
                return Network.connected ? "wifi" : "offline";
            }
            color: Network.connected ? Theme.text : Theme.textFaint
        }

        // A plus means charging
        Label {
            visible: Battery.available
            text: Math.round(Battery.percentage * 100) + "%" + (Battery.charging ? "+" : "")
            color: Battery.low ? Theme.danger : (Battery.charging ? Theme.sage : Theme.text)
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Panels.toggleControlCenter(root.screenName, false)
        onWheel: wheel => Audio.step(wheel.angleDelta.y > 0 ? 0.05 : -0.05)
    }
}
