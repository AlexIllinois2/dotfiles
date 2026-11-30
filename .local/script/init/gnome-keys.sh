#!/usr/bin/env bash

SCR="../gnome-key"
$SCR "custom0" "files" "<Super>e" "nautilus -w"
$SCR "custom10" "terminal" "<Primary><Alt>t" "gnome-terminal" # 新版为 ptyxis --new-window --maximize

$SCR "custom20" "brightness+" "<Primary><Alt><Shift>equal" "brightnessctl set +2.5%"
$SCR "custom21" "brightness-" "<Primary><Alt><Shift>minus" "brightnessctl set 2.5-%"

$SCR "custom30" "volume+" "<Primary><Alt><Shift>0" "$HOME/.local/script/volume up"
$SCR "custom31" "volume-" "<Primary><Alt><Shift>9" "$HOME/.local/script/volume down"
$SCR "custom32" "volume toggle" "<Primary><Alt><Shift>m" "$HOME/.local/script/volume toggle"

$SCR "custom40" "screenshot" "<Alt>a" 'sh -c "QT_QPA_PLATFORM=wayland flameshot gui"
'

