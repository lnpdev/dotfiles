import QtQuick
import qs.theme

// Label, thin track, value. Clicking the label triggers labelClicked (mute, etc).
Item {
    id: root

    property real value: 0
    property string label

    signal moved(real v)
    signal labelClicked

    readonly property real clamped: Math.max(0, Math.min(1, value))

    implicitHeight: 24

    Label {
        id: name
        width: 48
        height: parent.height
        text: root.label
        color: Theme.textMuted

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.labelClicked()
        }
    }

    Rectangle {
        id: track
        anchors.left: name.right
        anchors.right: percent.left
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        height: 4
        color: Theme.borderStrong

        Rectangle {
            width: parent.width * root.clamped
            height: parent.height
            color: Theme.accent
        }
    }

    // Taller than the track, so it is easy to grab with a touchpad
    MouseArea {
        anchors.left: track.left
        anchors.right: track.right
        height: parent.height
        cursorShape: Qt.PointingHandCursor

        function valueAt(x) {
            return Math.max(0, Math.min(1, x / width));
        }

        onPressed: mouse => root.moved(valueAt(mouse.x))
        onPositionChanged: mouse => {
            if (pressed)
                root.moved(valueAt(mouse.x));
        }
        onWheel: wheel => root.moved(Math.max(0, Math.min(1, root.value + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))))
    }

    Label {
        id: percent
        anchors.right: parent.right
        width: 28
        height: parent.height
        horizontalAlignment: Text.AlignRight
        text: Math.round(root.value * 100)
    }
}
