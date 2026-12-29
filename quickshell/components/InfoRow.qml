import QtQuick
import qs.theme

// Label on the left, value on the right. Clickable when interactive.
Item {
    id: root

    property string label
    property string value
    property color labelColor: Theme.textMuted
    property color valueColor: Theme.text
    property bool interactive: true

    signal clicked

    implicitHeight: 24

    Label {
        id: name
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        text: root.label
        color: mouse.containsMouse ? Theme.text : root.labelColor
    }

    Label {
        anchors.left: name.right
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        text: root.value
        textFormat: Text.PlainText
        color: root.valueColor
    }

    MouseArea {
        id: mouse
        enabled: root.interactive
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: root.clicked()
    }
}
