//@ pragma UseQApplication
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "core"
import "modules/frame"
import "modules/osd"
import "modules/settings"
import "modules/dashboard"
import "modules/launcher"

ShellRoot {
    id: root

    // Ensure non-visual core singletons & Hyprland sync initialize immediately
    readonly property var _config: Config
    readonly property var _theme: Theme
    readonly property var _hypr: HyprlandBridge
    readonly property var _audio: AudioService
    readonly property var _brightness: BrightnessService
    readonly property var _mako: MakoService
    readonly property var _kitty: KittyService
    readonly property var _launcher: LauncherService

    Ipc {}
    ScreenFrame {}
    OsdWindow {}
    SettingsWindow {}
    DashboardWindow {}
    LauncherWindow {}
}
