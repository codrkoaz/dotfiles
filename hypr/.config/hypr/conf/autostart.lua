-------------------
---- AUTOSTART ----
-------------------

-- Runs at login and on `hyprctl reload`. The pgrep guard prevents duplicates.
hl.exec_cmd("pgrep -x quickshell || (sleep 2; quickshell -c island > /tmp/island.log 2>&1)")
