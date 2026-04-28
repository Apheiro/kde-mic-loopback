#!/bin/bash

CACHE_DIR="$HOME/.cache/miclbk"

if [ ! -d "$CACHE_DIR" ]; then
    mkdir -p "$CACHE_DIR"
    echo "Directorio creado: $CACHE_DIR"
fi

PID_NAME="miclbk"
PWID_STATE_FILE="$CACHE_DIR/mic-loopback-pwid.index"
VOLUME_FILE="$CACHE_DIR/mic-loopback.volume"


DEFAULT_VOLUME=1
MAX_VOLUME=2
MIN_VOLUME=0
LATENCY=1

get_current_index() {
    if [ -f "$PWID_STATE_FILE" ]; then
        cat "$PWID_STATE_FILE"
    else
        echo ""
    fi
}

module_exists() {
    local idx=$(get_current_index)
    if [ -n "$idx" ]; then
        return 0
    fi
    return 1
}

get_volume() {
    local idx=$(get_current_index)
    if [ -n "$idx" ] && module_exists; then
        wpctl get-volume "$idx" | cut -d ":" -f 2
    else
        if [ -f "$VOLUME_FILE" ]; then
            cat "$VOLUME_FILE"
        else
            echo "$DEFAULT_VOLUME"
        fi
    fi
}

set_volume() {
    local volume=$1
    local idx=$(get_current_index)
    
    echo "$volume" > "$VOLUME_FILE"
    
    if module_exists; then
        wpctl set-volume "$idx" "$volume"
    fi
}

case "$1" in
    "status")
        if module_exists; then
            echo "active"
        else
            echo "inactive"
        fi
        ;;
    "set-volume")
        if [ -n "$2" ]; then
            set_volume "$2"
        fi
        ;;
    "get-volume")
            get_volume
   
        ;;
    "toggle")
        if module_exists; then
            INDEX=$(get_current_index)
            pw-cli destroy "$INDEX" 2>/dev/null
            rm -f "$PWID_STATE_FILE"
            echo "off"
        else
            SAVED_VOLUME=$(get_volume)
            pw-loopback --name "$PID_NAME" --latency "$LATENCY"&

            INDEX=$(wpctl status | grep "input.$PID_NAME" | cut -d "." -f 1 | awk '{print $2}' 2>&1)
            if [[ "$INDEX" =~ ^[0-9]+$ ]]; then
                echo "$INDEX" > "$PWID_STATE_FILE"
                wpctl set-volume "$INDEX" "$SAVED_VOLUME"
                echo "on"
            else
                echo "error: $INDEX"
            fi
        fi
        ;;
    
    *)
        echo "Uso: $0 {status|toggle|volume|set-volume <0-2>}"
        exit 1
        ;;
esac