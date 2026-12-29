import QtQuick
import Quickshell
import Quickshell.Io

// qs ipc call <target> <function>
Scope {
    IpcHandler {
        target: "launcher"

        function toggle(): void {
            Panels.toggleLauncher("", "");
        }
        function windows(): void {
            Panels.toggleLauncher("", ";");
        }
    }

    IpcHandler {
        target: "clipboard"

        function toggle(): void {
            Panels.toggleLauncher("", ":");
        }
    }

    IpcHandler {
        target: "menu"

        function toggle(): void {
            Panels.toggleMenu("", "");
        }
        // Pages: Network, Sound output, Capture, Wallpaper, Session
        function open(page: string): void {
            Panels.toggleMenu("", page);
        }
    }

    IpcHandler {
        target: "bar"

        function toggle(): void {
            Panels.barVisible = !Panels.barVisible;
        }
    }

    IpcHandler {
        target: "controlcenter"

        function toggle(): void {
            Panels.toggleControlCenter("", false);
        }
    }

    IpcHandler {
        target: "notifications"

        // History lives in the control center
        function toggle(): void {
            Panels.toggleControlCenter("", true);
        }
        function dnd(): void {
            Notifications.toggleDnd();
        }
        function clear(): void {
            Notifications.clear();
        }
    }

    // For keys that change the value themselves (pactl, brightnessctl)
    IpcHandler {
        target: "osd"

        function volume(): void {
            Audio.osdRequested();
        }
        function brightness(): void {
            Brightness.refresh(true);
        }
    }

    IpcHandler {
        target: "volume"

        function up(): void {
            Audio.step(0.05);
        }
        function down(): void {
            Audio.step(-0.05);
        }
        function mute(): void {
            Audio.toggleMute();
        }
    }

    IpcHandler {
        target: "brightness"

        function up(): void {
            Brightness.step(0.05);
        }
        function down(): void {
            Brightness.step(-0.05);
        }
        function refresh(): void {
            Brightness.refresh(true);
        }
    }
}
