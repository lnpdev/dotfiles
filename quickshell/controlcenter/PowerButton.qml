import QtQuick
import Quickshell
import qs.theme
import qs.services
import qs.components

// When confirm is set, the first click arms the button and the second one runs it
Rectangle {
    id: root

    property string label
    property var command: []
    property bool confirm: false
    property bool armed: false

    implicitWidth: text.implicitWidth + 16
    implicitHeight: 32
    color: armed ? Theme.danger : (mouse.containsMouse ? Theme.surface2 : "transparent")

    Label {
        id: text
        anchors.centerIn: parent
        text: root.armed ? "Sure?" : root.label
        color: root.armed ? Theme.bg : (mouse.containsMouse ? Theme.text : Theme.textMuted)
    }

    Timer {
        id: disarm
        interval: 3000
        onTriggered: root.armed = false
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (root.confirm && !root.armed) {
                root.armed = true;
                disarm.restart();
                return;
            }
            root.armed = false;
            Panels.closeAll();
            Quickshell.execDetached(root.command);
        }
    }
}
