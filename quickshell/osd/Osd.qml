import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components

// Small box under the clock for volume, brightness and do not disturb changes
Scope {
    id: root

    property string kind: "volume"
    property bool shown: false
    property bool ready: false

    readonly property bool isDnd: kind === "dnd"
    readonly property real value: kind === "volume" ? (Audio.muted ? 0 : Audio.volume) : Brightness.value
    readonly property string label: {
        if (isDnd)
            return Notifications.dnd ? "Do not disturb on" : "Do not disturb off";
        if (kind === "brightness")
            return "light";
        return Audio.muted ? "muted" : "vol";
    }

    function show(k) {
        // Skip startup noise, and the control center already shows sliders
        if (!ready || Panels.controlCenterOpen)
            return;
        kind = k;
        shown = true;
        hideTimer.restart();
    }

    Timer {
        interval: 1500
        running: true
        onTriggered: root.ready = true
    }

    Timer {
        id: hideTimer
        interval: 1500
        onTriggered: root.shown = false
    }

    Connections {
        target: Audio
        function onVolumeChanged() {
            root.show("volume");
        }
        function onMutedChanged() {
            root.show("volume");
        }
        function onOsdRequested() {
            root.show("volume");
        }
    }

    Connections {
        target: Brightness
        function onOsdRequested() {
            root.show("brightness");
        }
    }

    Connections {
        target: Notifications
        function onDndChanged() {
            root.show("dnd");
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property var modelData

            screen: modelData
            visible: root.shown || box.opacity > 0
            anchors.top: true
            margins.top: Panels.topInset
            implicitWidth: box.width
            implicitHeight: box.height
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "qs-osd"
            WlrLayershell.layer: WlrLayer.Overlay

            // Click-through
            mask: Region {}

            Rectangle {
                id: box

                width: 240
                height: 36
                color: Theme.bg
                border.color: Theme.borderStrong
                border.width: Theme.borderWidth

                opacity: root.shown ? 1 : 0
                Behavior on opacity {
                    NumberAnimation {
                        duration: Theme.animFast
                        easing.type: Easing.OutCubic
                    }
                }

                Label {
                    id: name
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.label
                    color: Theme.textMuted
                }

                Rectangle {
                    visible: !root.isDnd
                    anchors.left: name.right
                    anchors.leftMargin: 12
                    anchors.right: percent.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    height: 4
                    color: Theme.borderStrong

                    Rectangle {
                        height: parent.height
                        width: parent.width * Math.max(0, Math.min(1, root.value))
                        color: Theme.accent

                        Behavior on width {
                            NumberAnimation {
                                duration: Theme.animFast
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                }

                Label {
                    id: percent
                    visible: !root.isDnd
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    width: 28
                    horizontalAlignment: Text.AlignRight
                    text: Math.round(root.value * 100)
                }
            }
        }
    }
}
