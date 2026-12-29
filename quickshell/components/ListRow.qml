import QtQuick
import qs.theme

// One line of the launcher or the menu
Rectangle {
    id: root

    property string title
    property string hint
    property bool current: false
    property bool danger: false

    // The mouse moved over the row (not sent when the row appears under it)
    signal pointed
    signal clicked

    implicitHeight: Theme.rowHeight
    color: current ? Theme.surface2 : "transparent"

    Rectangle {
        visible: root.current
        width: 2
        height: parent.height
        color: root.danger ? Theme.danger : Theme.accent
    }

    Label {
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.right: hintLabel.left
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        text: root.title
        textFormat: Text.PlainText
        color: root.danger ? Theme.danger : (root.current ? Theme.text : Theme.textMuted)
    }

    Label {
        id: hintLabel
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, root.width * 0.5)
        text: root.hint
        textFormat: Text.PlainText
        font.pixelSize: 12
        color: root.danger ? Theme.danger : Theme.textFaint
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: root.pointed()
        onClicked: root.clicked()
    }
}
