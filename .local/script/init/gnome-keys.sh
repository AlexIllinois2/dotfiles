#!/usr/bin/env bash

SCR="../gnome-key"
$SCR "custom0" "files" "<Super>e" "nautilus -w"
$SCR "custom1" "brightness+" "<Primary><Alt><Shift>equal" "brightnessctl set +2.5%"
$SCR "custom2" "brightness-" "<Primary><Alt><Shift>minus" "brightnessctl set 2.5-%"
