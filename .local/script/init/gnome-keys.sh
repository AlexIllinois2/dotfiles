#!/usr/bin/env bash

SCR="../gnome-key"
$SCR "custom0" "files" "<Super>e" "nautilus -w"
$SCR "custom10" "terminal" "<Primary><Alt>t" "gnome-terminal" # 新版为 ptyxis --new-window --maximize
$SCR "custom20" "brightness+" "<Primary><Alt><Shift>equal" "brightnessctl set +2.5%"
$SCR "custom21" "brightness-" "<Primary><Alt><Shift>minus" "brightnessctl set 2.5-%"
