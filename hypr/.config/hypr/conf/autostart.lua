-------------------
---- AUTOSTART ----
-------------------

-- Start awww wallpaper daemon
hl.exec_cmd("pgrep -x awww-daemon || awww-daemon")

-- Start Quickshell Island
hl.exec_cmd("pgrep -x quickshell || (sleep 2; quickshell -c island > /tmp/island.log 2>&1)")
