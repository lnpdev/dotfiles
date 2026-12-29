pragma Singleton

import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Hyprland
import qs.theme

// Which popup is open, on which screen, and whether the bar is shown
Singleton {
    id: root

    property bool launcherOpen: false
    property bool menuOpen: false
    property bool controlCenterOpen: false
    property string screenName: ""

    // Text the launcher starts with (";" lists windows, ":" the clipboard)
    property string launcherPrefix: ""
    // Page the menu starts on
    property string menuPage: "Menu"
    // Open the control center with its notifications unfolded
    property bool showHistory: false

    property bool barVisible: true
    // Where floating things start, below the bar if there is one
    readonly property int topInset: (barVisible ? Theme.barHeight : 0) + Theme.gap

    readonly property bool isHyprland: !!Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE")

    function focusedScreen() {
        const monitor = isHyprland ? Hyprland.focusedMonitor : I3.focusedMonitor;
        return monitor?.name ?? "";
    }

    function isScreen(screen) {
        if (!screenName)
            return screen === Quickshell.screens[0];
        return screen.name === screenName;
    }

    function toggleLauncher(name, prefix) {
        const open = !launcherOpen;
        closeAll();
        if (open) {
            screenName = name || focusedScreen();
            launcherPrefix = prefix ?? "";
            launcherOpen = true;
        }
    }

    function toggleMenu(name, page) {
        const open = !menuOpen;
        closeAll();
        if (open) {
            screenName = name || focusedScreen();
            menuPage = page || "Menu";
            menuOpen = true;
        }
    }

    function toggleControlCenter(name, history) {
        const open = !controlCenterOpen;
        closeAll();
        if (open) {
            screenName = name || focusedScreen();
            showHistory = history === true;
            controlCenterOpen = true;
        }
    }

    function closeAll() {
        launcherOpen = false;
        menuOpen = false;
        controlCenterOpen = false;
    }
}
