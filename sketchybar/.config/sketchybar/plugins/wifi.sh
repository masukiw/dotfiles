#!/bin/bash

update() {
  source "$CONFIG_DIR/icons.sh"
  source "$CONFIG_DIR/colors.sh"
  SSID="$(/System/Library/PrivateFrameworks/Apple80211.framework/Resources/airport -I | awk -F ' SSID: '  '/ SSID: / {print $2}')"
  IP="$(ipconfig getifaddr en0)"

  if [ -n "$IP" ]; then
    ICON="$WIFI_CONNECTED"
    COLOR=$WHITE
    LABEL="$SSID ($IP)"
  else
    ICON="$WIFI_DISCONNECTED"
    COLOR=$RED
    LABEL="Disconnected"
  fi

  sketchybar --set $NAME icon="$ICON" icon.color=$COLOR label="$LABEL" label.color=$COLOR
}

click() {
  CURRENT_WIDTH="$(sketchybar --query $NAME | jq -r .label.width)"

  WIDTH=0
  if [ "$CURRENT_WIDTH" -eq "0" ]; then
    WIDTH=dynamic
  fi

  sketchybar --animate sin 20 --set $NAME label.width="$WIDTH"
}

case "$SENDER" in
  "wifi_change") update
  ;;
  "mouse.clicked") click
  ;;
esac
