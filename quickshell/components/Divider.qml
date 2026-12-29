import QtQuick
import QtQuick.Layouts
import qs.theme

// Line across the whole box, over the 12px side padding
Rectangle {
    Layout.fillWidth: true
    Layout.leftMargin: -12
    Layout.rightMargin: -12
    implicitHeight: 1
    color: Theme.border
}
