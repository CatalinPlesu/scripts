#!/usr/bin/env bash

# 1. Clean out the duplicate block completely so Meta+Return stops working
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "services" --group "kitty.desktop" --key "_launch" --delete

# 2. Map Alt + Number to SWITCH workspaces
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "kwin" --key "Switch to Desktop 1" "Alt+1,none,Switch to Desktop 1"
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "kwin" --key "Switch to Desktop 2" "Alt+2,none,Switch to Desktop 2"
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "kwin" --key "Switch to Desktop 3" "Alt+3,none,Switch to Desktop 3"
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "kwin" --key "Switch to Desktop 4" "Alt+4,none,Switch to Desktop 4"
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "kwin" --key "Switch to Desktop 5" "Alt+5,none,Switch to Desktop 5"

# 3. Map Alt + Shift + Number to MOVE windows (using shifted symbols)
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "kwin" --key "Window to Desktop 1" "Alt+!,none,Window to Desktop 1"
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "kwin" --key "Window to Desktop 2" "Alt+@,none,Window to Desktop 2"
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "kwin" --key "Window to Desktop 3" "Alt+#,none,Window to Desktop 3"
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "kwin" --key "Window to Desktop 4" "Alt+$,none,Window to Desktop 4"
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "kwin" --key "Window to Desktop 5" "Alt+%,none,Window to Desktop 5"

# 4. Map Alt + [ / ] to move to Next/Prev workspace
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "kwin" --key "Switch to Previous Desktop" "Alt+[,none,Switch to Previous Desktop"
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "kwin" --key "Switch to Next Desktop" "Alt+],none,Switch to Next Desktop"

# 5. Map Alt + Shift + [ / ] to MOVE windows to Next/Prev workspace
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "kwin" --key "Window to Previous Desktop" "Alt+\{,none,Window to Previous Desktop"
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "kwin" --key "Window to Next Desktop" "Alt+\},none,Window to Next Desktop"

# 6. Map Alt+Q to CLOSE the active window
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "kwin" --key "Window Close" "Alt+Q,none,Close Window"

# 7. Bind Alt+Return directly to Kitty top-level
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "kitty.desktop" --key "_k_friendly_name" "kitty"
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "kitty.desktop" --key "_launch" "Alt+Return,none,kitty"

# 8. Bind Alt+B directly to Zen Browser Flatpak
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "app.zen_browser.zen.desktop" --key "_k_friendly_name" "Zen Browser"
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "app.zen_browser.zen.desktop" --key "_launch" "Alt+B,none,Zen Browser"

# 9. Disable window transition/global animations
kwriteconfig6 --file ~/.config/kdeglobals --group "KDE" --key "AnimationDurationFactor" "0"
kwriteconfig6 --file ~/.config/kwinrc --group "Plugins" --key "slideEnabled" "false"

# 10. Bind Print key to Flameshot GUI
# Disable Spectacle default shortcuts
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "org.kde.spectacle.desktop" --key "RectangularRegionScreenShot" "none,none,Capture Rectangular Region"
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "org.kde.spectacle.desktop" --key "_launch" "none,none,Spectacle"

# Configure Flameshot Desktop shortcut
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "org.flameshot.Flameshot.desktop" --key "_k_friendly_name" "Flameshot"
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "org.flameshot.Flameshot.desktop" --key "_launch" "Print,none,Flameshot"
kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group "org.flameshot.Flameshot.desktop" --key "Capture" "Print,none,Take screenshot"

# 11. Force configuration cache wipe on Wayland
kquitapp6 kwin_x11 || kquitapp6 kwin_wayland || kwin_x11 --replace & kwin_wayland --replace &
systemctl --user restart plasma-kglobalaccel.service
