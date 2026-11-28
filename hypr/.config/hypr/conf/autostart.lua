
-------------------
---- AUTOSTART ----
-------------------

-- Run applications after the configuration is applied
hl.on("config.reloaded", function()

    -- Start awww wallpaper daemon if it is not running
    hl.exec_cmd("pgrep -x awww-daemon || awww-daemon")

    -- Start Quickshell Island if it is not running
    hl.exec_cmd("pgrep -x quickshell || (sleep 2; quickshell -c island > /tmp/island.log 2>&1)")

end)
