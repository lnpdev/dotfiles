import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components

// Apps by default. The first character switches mode:
//   ;  open windows
//   :  clipboard history
//   =  math
Overlay {
    id: win

    readonly property int maxRows: 7
    property int sel: 0

    readonly property string mode: ";:=".includes(input.text[0] ?? " ") ? input.text[0] : ""
    readonly property string query: (mode ? input.text.slice(1) : input.text).trim().toLowerCase()

    readonly property var apps: Array.from(DesktopEntries.applications.values).filter(e => !e.noDisplay).sort((a, b) => a.name.localeCompare(b.name))
    // Read here so that the clipboard watcher starts with the shell
    readonly property var clips: Clipboard.entries

    // Each result: title, hint, run()
    readonly property var results: {
        switch (mode) {
        case ";":
            return windowResults();
        case ":":
            return clips.filter(t => t.toLowerCase().includes(query)).map(t => ({
                        title: t.slice(0, 300).replace(/\s+/g, " ").trim(),
                        hint: "",
                        run: () => Clipboard.copy(t)
                    }));
        case "=":
            {
                const value = calc(query);
                return value === null ? [] : [
                    {
                        title: value,
                        hint: "Enter to copy",
                        run: () => Clipboard.copy(value)
                    }
                ];
            }
        }
        return appResults();
    }

    function appResults() {
        const found = !query ? apps : apps.map(e => ({
                    entry: e,
                    score: score(e, query)
                })).filter(r => r.score > 0).sort((a, b) => b.score - a.score).map(r => r.entry);
        return found.map(e => ({
                    title: e.name,
                    hint: e.genericName ?? "",
                    run: () => e.execute()
                }));
    }

    function windowResults() {
        if (!Panels.isHyprland)
            return [];
        return Array.from(Hyprland.toplevels.values).map(w => {
            const app = (w.wayland?.appId ?? "").split(".").pop();
            const space = w.workspace?.name ?? "";
            return {
                title: w.title || app,
                hint: app + ", " + (space.startsWith("special:") ? "scratchpad" : space),
                run: () => w.wayland?.activate()
            };
        }).filter(w => (w.title + " " + w.hint).toLowerCase().includes(query));
    }

    // Prefix > substring > generic name / keywords > fuzzy subsequence
    function score(entry, q) {
        const name = entry.name.toLowerCase();
        if (name.startsWith(q))
            return 100 - name.length * 0.1;
        const idx = name.indexOf(q);
        if (idx >= 0)
            return 80 - idx;
        const extra = ((entry.genericName ?? "") + " " + Array.from(entry.keywords ?? []).join(" ")).toLowerCase();
        if (extra.includes(q))
            return 50;
        let j = 0, last = -1, gaps = 0;
        for (let i = 0; i < name.length && j < q.length; i++) {
            if (name[i] === q[j]) {
                if (last >= 0)
                    gaps += i - last - 1;
                last = i;
                j++;
            }
        }
        return j === q.length ? Math.max(1, 30 - gaps) : 0;
    }

    // + - * / % ^ and parentheses, with a comma or a dot for decimals.
    // Returns null while the expression is not complete.
    function calc(source) {
        const s = source.replace(/,/g, ".").replace(/\s+/g, "");
        let i = 0;

        function sum() {
            let v = product();
            while (s[i] === "+" || s[i] === "-")
                v = s[i++] === "+" ? v + product() : v - product();
            return v;
        }
        function product() {
            let v = unary();
            while (s[i] === "*" || s[i] === "/" || s[i] === "%") {
                const op = s[i++];
                const r = unary();
                v = op === "*" ? v * r : (op === "/" ? v / r : v % r);
            }
            return v;
        }
        function unary() {
            if (s[i] === "-") {
                i++;
                return -unary();
            }
            return power();
        }
        function power() {
            const base = atom();
            if (s[i] !== "^")
                return base;
            i++;
            return Math.pow(base, unary());
        }
        function atom() {
            if (s[i] === "(") {
                i++;
                const v = sum();
                if (s[i] !== ")")
                    throw new Error("missing )");
                i++;
                return v;
            }
            const number = /^\d*\.?\d+/.exec(s.slice(i));
            if (!number)
                throw new Error("expected a number");
            i += number[0].length;
            return parseFloat(number[0]);
        }

        try {
            const v = sum();
            return i === s.length && Number.isFinite(v) ? String(parseFloat(v.toPrecision(12))) : null;
        } catch (e) {
            return null;
        }
    }

    function move(d) {
        const n = results.length;
        if (n > 0)
            sel = (sel + d + n) % n;
        list.positionViewAtIndex(sel, ListView.Contain);
    }

    function launch(index) {
        const result = results[index];
        if (!result)
            return;
        Panels.closeAll();
        result.run();
    }

    open: Panels.launcherOpen && Panels.isScreen(modelData)
    panelWidth: Math.min(560, width - Theme.gap * 4)
    WlrLayershell.namespace: "qs-launcher"

    onOpenChanged: {
        if (open) {
            if (Panels.isHyprland)
                Hyprland.refreshToplevels();
            input.text = Panels.launcherPrefix;
            sel = 0;
            list.positionViewAtBeginning();
            input.forceActiveFocus();
        }
    }

    Column {
        width: parent.width

        Item {
            width: parent.width
            height: 40

            Label {
                id: prompt
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                text: ">"
                font.pixelSize: Theme.fontLarge
                color: Theme.accent
            }

            TextInput {
                id: input

                anchors.left: prompt.right
                anchors.leftMargin: 10
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.text
                selectionColor: Theme.accent
                selectedTextColor: Theme.bg
                font.family: Theme.font
                font.pixelSize: Theme.fontLarge
                clip: true

                onTextChanged: {
                    win.sel = 0;
                    list.positionViewAtBeginning();
                }

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: input.text === ""
                    text: "Search apps"
                    font.pixelSize: Theme.fontLarge
                    color: Theme.textFaint
                }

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
                        win.launch(win.sel);
                        break;
                    default:
                        return;
                    }
                    event.accepted = true;
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 1
            color: Theme.border
        }

        Item {
            width: parent.width
            height: Math.max(1, Math.min(win.results.length, win.maxRows)) * Theme.rowHeight

            Label {
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                visible: win.results.length === 0
                text: win.mode === "=" ? "Type a calculation" : "Nothing found"
                color: Theme.textFaint
            }

            ListView {
                id: list

                anchors.fill: parent
                model: win.results
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                delegate: ListRow {
                    required property var modelData
                    required property int index

                    width: list.width
                    title: modelData.title
                    hint: modelData.hint
                    current: index === win.sel
                    onPointed: win.sel = index
                    onClicked: win.launch(index)
                }
            }
        }
    }
}
