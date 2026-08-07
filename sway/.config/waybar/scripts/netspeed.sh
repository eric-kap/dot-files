#!/bin/sh
# Streams continuously (no interval/signal set on the module). Each update
# must be a single JSON line -- waybar's i3blocks-style multi-line text/
# tooltip parsing only applies to one-shot exec, not a self-looping script.
interval=2
prev_rx=0
prev_tx=0
prev_iface=""

human() {
    awk -v b="$1" 'BEGIN {
        split("B K M G", u, " ")
        i = 1
        x = b
        while (x >= 1024 && i < 4) { x /= 1024; i++ }
        printf "%.1f%s/s", x, u[i]
    }'
}

json() {
    printf '{"text": "%s", "tooltip": "%s"}\n' "$1" "$2"
}

json "󰇚 … 󰕒 …" "detecting interface"

while true; do
    iface=$(ip route get 1.1.1.1 2>/dev/null | awk '{for (i=1;i<=NF;i++) if ($i=="dev") print $(i+1)}')

    if [ -z "$iface" ] || [ ! -d "/sys/class/net/$iface" ]; then
        json "󰈂 no link" "no default route"
        prev_iface=""
        sleep "$interval"
        continue
    fi

    rx=$(cat "/sys/class/net/$iface/statistics/rx_bytes")
    tx=$(cat "/sys/class/net/$iface/statistics/tx_bytes")

    if [ "$iface" = "$prev_iface" ]; then
        down=$(( (rx - prev_rx) / interval ))
        up=$(( (tx - prev_tx) / interval ))
        json "󰇚 $(human "$down") 󰕒 $(human "$up")" "$iface"
    fi

    prev_rx=$rx
    prev_tx=$tx
    prev_iface=$iface
    sleep "$interval"
done
