pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

import "."

Scope {
    id: root

    IpcHandler {
        target: "settings"

        function toggle(): void {
            ShellState.toggleSettings();
        }

        function open(): void {
            ShellState.openSettings("");
        }

        function close(): void {
            ShellState.closeSettings();
        }

        function openPage(page: string): void {
            ShellState.openSettings(page);
        }

        function setTheme(presetId: string): void {
            const presets = ThemePresets.presets;
            for (let i = 0; i < presets.length; i++) {
                if (presets[i].id === presetId) {
                    Config.selectPreset(presetId, false);
                    return;
                }
            }
        }
    }

    IpcHandler {
        target: "dashboard"

        function toggle(): void {
            ShellState.toggleDashboard();
        }

        function open(): void {
            ShellState.openDashboard();
        }

        function close(): void {
            ShellState.closeDashboard();
        }
    }

    IpcHandler {
        target: "osd"

        function showVolume(): void {
            ShellState.showOsd("volume");
        }

        function showBrightness(): void {
            ShellState.showOsd("brightness");
        }
    }

    IpcHandler {
        target: "mako"

        function sync(): void {
            MakoService.syncNow();
        }

        function test(): void {
            MakoService.sendTestNotification();
        }

        function dismissAll(): void {
            MakoService.dismissAll();
        }
    }

    IpcHandler {
        target: "kitty"

        function sync(): void {
            KittyService.syncNow();
        }
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            ShellState.toggleLauncher();
        }

        function open(): void {
            ShellState.openLauncher();
        }

        function close(): void {
            ShellState.closeLauncher();
        }

        function setLayout(layoutId: string): void {
            const valid = ["spotlight", "list", "grid", "split", "launchpad", "drawer"];
            if (valid.indexOf(layoutId) !== -1)
                Config.launcher.layout = layoutId;
        }
    }

    IpcHandler {
        target: "shell"

        function reload(): void {
            Qt.callLater(() => Quickshell.reload(false));
        }
    }
}
