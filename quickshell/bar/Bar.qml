import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components

PanelWindow {
    id: bar

    required property var modelData

    readonly property var activeWindow: ToplevelManager.activeToplevel

    screen: modelData
    visible: Panels.barVisible
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    exclusiveZone: implicitHeight
    color: Theme.bg
    WlrLayershell.namespace: "qs-bar"

    Item {
        anchors.fill: parent

        // Bottom edge line
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: Theme.border
        }

        Workspaces {
            id: workspaces
            anchors.left: parent.left
            height: parent.height - 1
            screenName: bar.modelData.name
        }

        // App, then window title
        Label {
            id: app
            anchors.left: workspaces.right
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            // "org.kde.dolphin" reads better as "dolphin"
            text: (bar.activeWindow?.appId ?? "").split(".").pop().toLowerCase()
            textFormat: Text.PlainText
        }

        Label {
            anchors.left: app.right
            anchors.leftMargin: 10
            anchors.right: clock.left
            anchors.rightMargin: 24
            anchors.verticalCenter: parent.verticalCenter
            text: bar.activeWindow?.title ?? ""
            textFormat: Text.PlainText
            color: Theme.textMuted
        }

        Clock {
            id: clock
            anchors.centerIn: parent
        }

        StatusArea {
            anchors.right: parent.right
            height: parent.height - 1
            screenName: bar.modelData.name
        }
    }
}
