import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services

// Full screen layer with one floating box. Escape or a click outside closes it.
// Put a single Column inside: the box takes its height.
PanelWindow {
    id: win

    required property var modelData

    property bool open: false
    property int panelWidth: 300
    property real panelX: Math.round((width - panelWidth) / 2)
    property real panelY: Math.round(height / 6)

    default property alias content: body.data

    screen: modelData
    visible: open || panel.opacity > 0
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    MouseArea {
        anchors.fill: parent
        onClicked: Panels.closeAll()
    }

    Rectangle {
        id: panel

        x: win.panelX
        y: win.panelY
        width: win.panelWidth
        height: body.height + Theme.borderWidth * 2
        color: Theme.bg
        border.color: Theme.borderStrong
        border.width: Theme.borderWidth

        opacity: win.open ? 1 : 0
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.animFast
                easing.type: Easing.OutCubic
            }
        }

        Keys.onEscapePressed: Panels.closeAll()

        // Swallow clicks so they don't reach the backdrop
        MouseArea {
            anchors.fill: parent
        }

        Item {
            id: body

            x: Theme.borderWidth
            y: Theme.borderWidth
            width: panel.width - Theme.borderWidth * 2
            height: childrenRect.height
        }
    }
}
