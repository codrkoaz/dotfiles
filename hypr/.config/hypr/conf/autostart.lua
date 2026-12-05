-------------------
---- AUTOSTART ----
-------------------

-- Run applications after the configuration is applied
hl.on("hyprland.start", function ()
    -- Start wallpaper daemon
    hl.exec_cmd("pgrep -x awww-daemon || awww-daemon")

    -- Restore the last selected wallpaper
    hl.exec_cmd('sleep 1; "$HOME/Dev/dotfiles/scripts/island-wallpaper-restore"')

    -- Start Quickshell Island
    hl.exec_cmd("pgrep -x quickshell || (sleep 2; quickshell -c island > /tmp/island.log 2>&1)")
end)