import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking as Nm
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components

// Keyboard menu. Arrows move, Enter opens or runs, Backspace goes back.
Overlay {
    id: win

    readonly property int maxRows: 10
    readonly property string wallpaperDir: Quickshell.env("HOME") + "/dotfiles/walls"
    readonly property string captureDir: Quickshell.env("HOME") + "/Pictures/Screenshots"

    property string page: "Menu"
    property int sel: 0
    // Row waiting for a second Enter
    property int armed: -1

    property var wallpapers: []
    // Network being joined, and the name of the last one that failed
    property var joining: null
    property string failed: ""

    // Each item: title, hint, then either page or run().
    // keep leaves the menu open after run(), confirm asks for Enter twice.
    readonly property var items: {
        switch (page) {
        case "Network":
            return networkItems();
        case "Sound output":
            return Audio.sinks.map(n => ({
                        title: Audio.sinkName(n),
                        hint: n === Audio.sink ? "active" : "",
                        keep: true,
                        run: () => Audio.setSink(n)
                    }));
        case "Capture":
            // The short wait lets the menu fade out of the picture
            return [
                {
                    title: "Region to clipboard",
                    hint: "SUPER+G",
                    run: () => shoot("-m region --clipboard-only")
                },
                {
                    title: "Window",
                    hint: "",
                    run: () => shoot("-m window -m active -o \"$1\"")
                },
                {
                    title: "Full screen",
                    hint: "",
                    run: () => shoot("-m output -m active -o \"$1\"")
                }
            ];
        case "Wallpaper":
            return wallpapers.map(path => ({
                        title: path.split("/").pop(),
                        hint: "",
                        keep: true,
                        run: () => Quickshell.execDetached(["awww", "img", path])
                    }));
        case "Session":
            return [
                {
                    title: "Lock",
                    hint: "SUPER+L",
                    run: () => Quickshell.execDetached(["hyprlock"])
                },
                {
                    title: "Sleep",
                    hint: "",
                    run: () => Quickshell.execDetached(["systemctl", "suspend"])
                },
                {
                    title: "Restart",
                    hint: "",
                    confirm: true,
                    run: () => Quickshell.execDetached(["systemctl", "reboot"])
                },
                {
                    title: "Shut down",
                    hint: "",
                    confirm: true,
                    run: () => Quickshell.execDetached(["systemctl", "poweroff"])
                }
            ];
        case "Password":
            return [];
        }
        return [
            {
                title: "Network",
                hint: Network.name || "offline",
                page: "Network"
            },
            {
                title: "Sound output",
                hint: ">",
                page: "Sound output"
            },
            {
                title: "Capture",
                hint: ">",
                page: "Capture"
            },
            {
                title: "Wallpaper",
                hint: ">",
                page: "Wallpaper"
            },
            {
                title: "Do not disturb",
                hint: Notifications.dnd ? "on" : "off",
                keep: true,
                run: () => Notifications.toggleDnd()
            },
            {
                title: "Session",
                hint: ">",
                page: "Session"
            }
        ];
    }

    function networkItems() {
        const toggle = {
            title: Network.wifiEnabled ? "Turn Wi-Fi off" : "Turn Wi-Fi on",
            hint: "",
            keep: true,
            run: () => Network.setWifi(!Network.wifiEnabled)
        };
        if (!Network.wifiEnabled || !Network.wifiDevice)
            return [toggle];

        // Not sorted by signal, so rows don't move under the selection
        const rank = n => n.connected ? 0 : (n.known ? 1 : 2);
        const networks = Array.from(Network.wifiDevice.networks.values).filter(n => n.name).sort((a, b) => rank(a) - rank(b) || a.name.localeCompare(b.name));
        return [...networks.map(n => ({
                        title: n.name,
                        hint: networkHint(n),
                        keep: true,
                        run: () => join(n)
                    })), toggle];
    }

    function networkHint(n) {
        if (n.connected)
            return "connected";
        if (n.stateChanging)
            return "connecting";
        if (n.name === failed)
            return "failed";
        if (n.known)
            return "saved";
        return isOpen(n) ? "open" : "";
    }

    function isOpen(n) {
        return n.security === Nm.WifiSecurityType.Open || n.security === Nm.WifiSecurityType.Owe;
    }

    function join(n) {
        if (n.connected)
            return;
        const retry = n.name === failed;
        joining = n;
        failed = "";
        if (isOpen(n) || (n.known && !retry)) {
            n.connect();
        } else if ([Nm.WifiSecurityType.WpaPsk, Nm.WifiSecurityType.Wpa2Psk, Nm.WifiSecurityType.Sae].includes(n.security)) {
            go("Password");
        } else {
            // Enterprise networks need more than a password
            Panels.closeAll();
            Quickshell.execDetached(["kitty", "nmtui"]);
        }
    }

    function shoot(args) {
        Quickshell.execDetached(["sh", "-c", "sleep 0.3; exec hyprshot " + args, "sh", captureDir]);
    }

    function go(name) {
        page = name;
        sel = 0;
        armed = -1;
        list.positionViewAtBeginning();
        if (name === "Wallpaper")
            finder.running = true;
        if (name === "Password") {
            password.text = "";
            password.forceActiveFocus();
        } else {
            keys.forceActiveFocus();
        }
    }

    function back() {
        if (page === "Menu")
            Panels.closeAll();
        else
            go(page === "Password" ? "Network" : "Menu");
    }

    function move(d) {
        const n = items.length;
        armed = -1;
        if (n > 0)
            sel = (sel + d + n) % n;
        list.positionViewAtIndex(sel, ListView.Contain);
    }

    function pick(index) {
        const item = items[index];
        if (!item)
            return;
        if (item.page) {
            go(item.page);
            return;
        }
        if (item.confirm && armed !== index) {
            armed = index;
            return;
        }
        armed = -1;
        if (!item.keep)
            Panels.closeAll();
        item.run();
    }

    open: Panels.menuOpen && Panels.isScreen(modelData)
    panelWidth: 320
    WlrLayershell.namespace: "qs-menu"

    onOpenChanged: {
        if (open) {
            failed = "";
            go(Panels.menuPage);
        } else {
            password.text = "";
        }
    }

    // The list can get shorter while it is open (networks come and go)
    onItemsChanged: {
        if (sel >= items.length)
            sel = Math.max(0, items.length - 1);
    }

    Binding {
        target: Network.wifiDevice
        property: "scannerEnabled"
        value: true
        when: win.open && win.page === "Network" && Network.wifiDevice !== null
    }

    Connections {
        target: win.joining
        function onConnectionFailed() {
            win.failed = win.joining?.name ?? "";
        }
    }

    Process {
        id: finder
        command: ["find", "-L", win.wallpaperDir, "-maxdepth", "1", "-type", "f"]
        stdout: StdioCollector {
            onStreamFinished: win.wallpapers = text.split("\n").filter(p => p).sort()
        }
    }

    Column {
        width: parent.width

        Item {
            width: parent.width
            height: 30

            Label {
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                text: win.page === "Password" ? (win.joining?.name ?? "") : win.page
                textFormat: Text.PlainText
                color: Theme.accent
            }

            Label {
                visible: win.page !== "Menu"
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                text: win.page === "Password" ? "Enter to join" : "Backspace"
                font.pixelSize: 12
                color: Theme.textFaint
            }
        }

        Rectangle {
            width: parent.width
            height: 1
            color: Theme.border
        }

        Item {
            id: keys

            width: parent.width
            height: Math.max(1, Math.min(win.items.length, win.maxRows)) * Theme.rowHeight

            Keys.onPressed: event => {
                switch (event.key) {
                case Qt.Key_Down:
                case Qt.Key_Tab:
                    win.move(1);
                    break;
                case Qt.Key_Up:
                case Qt.Key_Backtab:
                    win.move(-1);
                    break;
                case Qt.Key_Return:
                case Qt.Key_Enter:
                case Qt.Key_Right:
                    // Holding Enter must not confirm a restart
                    if (!event.isAutoRepeat)
                        win.pick(win.sel);
                    break;
                case Qt.Key_Backspace:
                case Qt.Key_Left:
                    win.back();
                    break;
                default:
                    return;
                }
                event.accepted = true;
            }

            Label {
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                visible: win.items.length === 0 && win.page !== "Password"
                text: "Nothing here"
                color: Theme.textFaint
            }

            ListView {
                id: list

                anchors.fill: parent
                model: win.items
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                delegate: ListRow {
                    required property var modelData
                    required property int index

                    width: list.width
                    title: modelData.title
                    hint: danger ? "Enter again to confirm" : modelData.hint
                    current: index === win.sel
                    danger: index === win.armed
                    onPointed: {
                        if (win.sel !== index) {
                            win.sel = index;
                            win.armed = -1;
                        }
                    }
                    onClicked: win.pick(index)
                }
            }

            TextInput {
                id: password

                visible: win.page === "Password"
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                echoMode: TextInput.Password
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
                clip: true

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: password.text === ""
                    text: "Password"
                    color: Theme.textFaint
                }

                function submit() {
                    if (text === "")
                        return;
                    win.joining?.connectWithPsk(text);
                    text = "";
                    win.go("Network");
                }

                // Unused keys would reach the list handler behind.
                // Enter is taken here too, or it would also pick a row.
                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        submit();
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Backspace && text === "") {
                        win.back();
                        event.accepted = true;
                    } else if ([Qt.Key_Left, Qt.Key_Right, Qt.Key_Up, Qt.Key_Down, Qt.Key_Tab, Qt.Key_Backtab].includes(event.key)) {
                        event.accepted = true;
                    }
                }
            }
        }
    }
}
