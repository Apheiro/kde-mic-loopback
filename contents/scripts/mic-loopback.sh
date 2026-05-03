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
DEFAULT_DELAY_MS=0
DEFAULT_BUFFER_LATENCY=0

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

is_numeric_delay() {
    [[ "$1" =~ ^([0-9]+([.][0-9]*)?|[.][0-9]+)$ ]]
}

is_integer() {
    [[ "$1" =~ ^[0-9]+$ ]]
}

delay_ms_to_seconds() {
    local delay_ms=$1

    if ! is_numeric_delay "$delay_ms"; then
        delay_ms=$DEFAULT_DELAY_MS
    fi

    awk -v delay_ms="$delay_ms" 'BEGIN { printf "%.6f", delay_ms / 1000 }'
}

normalize_buffer_latency() {
    local buffer_latency=$1

    if ! is_integer "$buffer_latency"; then
        buffer_latency=$DEFAULT_BUFFER_LATENCY
    fi

    if [ "$buffer_latency" -gt 1000 ]; then
        buffer_latency=1000
    fi

    echo "$buffer_latency"
}

set_volume() {
    local volume=$1
    local idx=$(get_current_index)
    
    echo "$volume" > "$VOLUME_FILE"
    
    if module_exists; then
        wpctl set-volume "$idx" "$volume"
    fi
}

stop_loopback() {
    local idx=$(get_current_index)

    if [ -n "$idx" ]; then
        pw-cli destroy "$idx" 2>/dev/null
        rm -f "$PWID_STATE_FILE"
    fi
}

start_loopback() {
    local delay_ms=$1
    local saved_volume=$2
    local buffer_latency=$3
    local delay_seconds
    local index

    delay_seconds=$(delay_ms_to_seconds "$delay_ms")
    buffer_latency=$(normalize_buffer_latency "$buffer_latency")

    if [ "$buffer_latency" -gt 0 ]; then
        pw-loopback --name "$PID_NAME" --delay "$delay_seconds" --latency "$buffer_latency" &
    else
        pw-loopback --name "$PID_NAME" --delay "$delay_seconds" &
    fi

    index=$(wpctl status | grep "input.$PID_NAME" | cut -d "." -f 1 | awk '{print $2}' 2>&1)
    if [[ "$index" =~ ^[0-9]+$ ]]; then
        echo "$index" > "$PWID_STATE_FILE"
        wpctl set-volume "$index" "$saved_volume"
        echo "on"
    else
        echo "error: $index"
    fi
}

restart_loopback() {
    local delay_ms=$1
    local buffer_latency=$2
    local saved_volume

    saved_volume=$(get_volume)
    stop_loopback
    start_loopback "$delay_ms" "$saved_volume" "$buffer_latency"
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
    "restart")
        restart_loopback "$2" "$3"
        ;;
    "toggle")
        if module_exists; then
            stop_loopback
            echo "off"
        else
            start_loopback "$2" "$(get_volume)" "$3"
        fi
        ;;
    
    *)
        echo "Uso: $0 {status|toggle [delay-ms] [buffer-latency]|restart [delay-ms] [buffer-latency]|volume|set-volume <0-2>}"
        exit 1
        ;;
esac
