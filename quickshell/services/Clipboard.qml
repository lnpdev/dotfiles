pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Text clipboard history. Kept in memory only, so it is gone after a restart.
Singleton {
    id: root

    readonly property int maxEntries: 50

    // Newest first
    property var entries: []

    function add(text) {
        if (!text.trim() || text.length > 200000)
            return;
        entries = [text, ...entries.filter(e => e !== text)].slice(0, maxEntries);
    }

    function copy(text) {
        Quickshell.execDetached(["wl-copy", "--", text]);
    }

    // Entries are separated by the ASCII record separator.
    // Password managers mark their copies as sensitive: those are skipped.
    Process {
        running: true
        command: ["wl-paste", "--type", "text", "--watch", "sh", "-c", "[ \"$CLIPBOARD_STATE\" = sensitive ] && exit 0; cat; printf '\\036'"]
        stdout: SplitParser {
            splitMarker: "\u001e"
            onRead: data => root.add(data)
        }
    }
}
