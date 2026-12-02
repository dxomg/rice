#!/bin/bash

ADB="adb"

# ---------------- PC / SSH CONFIG ----------------
# Credentials are intentionally not stored in this repo.
# Set RICE_SSH_TARGET / RICE_SSH_PASS, or put the password in
# ~/.config/i3/.ssh_pass (gitignored). You'll be prompted if missing.
SSH_TARGET="${RICE_SSH_TARGET:-}"
SSH_PASS="${RICE_SSH_PASS:-}"

load_ssh_creds() {
    if [ -z "$SSH_TARGET" ]; then
        read -rp "SSH target (user@host): " SSH_TARGET
    fi
    if [ -z "$SSH_PASS" ]; then
        if [ -f "$HOME/.config/i3/.ssh_pass" ]; then
            SSH_PASS="$(cat "$HOME/.config/i3/.ssh_pass")"
        else
            read -rsp "SSH password: " SSH_PASS
            echo
        fi
    fi
}

# ---------------- TARGET SELECTION ----------------

select_target() {
    echo "=============================="
    echo " Select Target Device"
    echo "=============================="
    echo "1) Tablet (Android / ADB)"
    echo "2) PC (Linux / SSH)"
    echo ""
    read -p "Choose [1-2]: " TARGET_TYPE

    case "$TARGET_TYPE" in
        2)
            TARGET_MODE="PC"
            load_ssh_creds
            echo "→ Selected Mode: PC"
            ;;
        *)
            TARGET_MODE="TABLET"
            echo "→ Selected Mode: Tablet"
            ;;
    esac
}

select_target

# ---------------- SCRIPT STORAGE ----------------

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LAST_WIFI_FILE="$SCRIPT_DIR/.last_wifi"
VNC_GEOM_FILE="$HOME/.config/i3/.vnc_geometry"

# ---------------- WIFI ----------------

wifi_scan() {
    $ADB shell cmd wifi list-scan-results
}

wifi_saved() {
    $ADB shell cmd wifi list-networks
}

wifi_enable() {
    echo "Enabling WiFi..."
    $ADB shell cmd wifi set-wifi-enabled enabled
}

wifi_disable() {
    echo "Disabling WiFi..."
    $ADB shell cmd wifi set-wifi-enabled disabled
}

# ---------------- BRIGHTNESS ----------------

set_brightness() {
    PERCENT=$1
    [ "$PERCENT" -lt 0 ] && PERCENT=0
    [ "$PERCENT" -gt 100 ] && PERCENT=100

    if [ "$TARGET_MODE" = "PC" ]; then
        echo "Setting PC Brightness via SSH..."
        sshpass -p "$SSH_PASS" ssh -o StrictHostKeyChecking=no "$SSH_TARGET" "brightnessctl set ${PERCENT}%"
        echo "PC Brightness: ${PERCENT}%"
    else
        VALUE=$((PERCENT * 255 / 100))
        $ADB shell settings put system screen_brightness "$VALUE"
        echo "Tablet Brightness: $PERCENT% ($VALUE/255)"
    fi
}

# ---------------- LAST WIFI ----------------

save_last_wifi() {
    SSID="$1"
    PASS="$2"
    echo "$SSID|$PASS" > "$LAST_WIFI_FILE"
}

connect_last_wifi() {
    if [ ! -f "$LAST_WIFI_FILE" ]; then
        echo "❌ No last WiFi saved"
        return
    fi

    DATA=$(cat "$LAST_WIFI_FILE")
    SSID=$(echo "$DATA" | cut -d'|' -f1)
    PASS=$(echo "$DATA" | cut -d'|' -f2)

    echo "🔄 Reconnecting to last WiFi: $SSID"
    wifi_connect "$SSID" "$PASS"
}

# ---------------- WIFI CONNECT ----------------

get_network_id_by_ssid() {
    SSID="$1"

    $ADB shell cmd wifi list-networks | awk -v target="$SSID" '
        NR==1 {next}
        {
            id=$1
            ssid=""
            for (i=2; i<=NF; i++) {
                ssid = ssid $i
                if (i<NF) ssid = ssid " "
            }
            if (ssid == target) {
                print id
            }
        }
    '
}

wifi_connect() {
    SSID="$1"
    PASS="$2"

    echo "➡ Connecting to: $SSID"

    save_last_wifi "$SSID" "$PASS"

    if [ -n "$PASS" ]; then
        echo "🔐 Direct connect..."
        $ADB shell cmd wifi connect-network "$SSID" wpa2 "$PASS"
        return
    fi

    NET_ID=$(get_network_id_by_ssid "$SSID")

    if [ -n "$NET_ID" ]; then
        echo "📡 Using saved network ID: $NET_ID"
        $ADB shell cmd wifi connect-network "$NET_ID"
        return
    fi

    echo "❌ Network not found"
}

# ---------------- USB TETHER ----------------

get_pc_usb_ip() {
    IFACE=$(ip -o link show up | awk -F': ' '{print $2}' | \
        grep -E '^usb|^rndis|^enx|^wwan' | head -n1)

    [ -z "$IFACE" ] && return 1

    for i in $(seq 1 10); do
        IP=$(ip -4 addr show "$IFACE" | awk '/inet /{print $2}' | cut -d/ -f1)
        [ -n "$IP" ] && break
        sleep 1
    done

    echo "$IP"
}

ensure_usb_tether() {
    IP=$(get_pc_usb_ip)

    if [ -n "$IP" ]; then
        echo "$IP"
        return
    fi

    echo "Enabling USB tether..."
    $ADB shell svc usb setFunctions rndis
    sleep 4

    get_pc_usb_ip
}

usb_on() {
    echo "USB ON..."
    $ADB shell svc usb setFunctions rndis
    sleep 3

    IP=$(get_pc_usb_ip)

    echo "PC IP: $IP"
}

usb_off() {
    echo "USB OFF..."
    $ADB shell svc usb setFunctions none
}

# ---------------- VNC GEOMETRY ----------------

update_vnc_geometry() {
    OUT="$1"
    DEFAULT_RES="$2"

    GEOM=$(xrandr | awk -v o="$OUT" '
        $1 == o && $2 == "connected" {
            for (i=1;i<=NF;i++) {
                if ($i ~ /^[0-9]+x[0-9]+\+[0-9]+\+[0-9]+$/) {
                    print $i
                    exit
                }
            }
        }
    ')

    if [ -z "$GEOM" ]; then
        GEOM="${DEFAULT_RES}+0+0"
    fi

    mkdir -p "$(dirname "$VNC_GEOM_FILE")"
    echo "$GEOM" > "$VNC_GEOM_FILE"
}

# ---------------- VNC RESTART ----------------

restart_x11vnc() {
    echo "🔄 Restarting x11vnc with new geometry..."
    pkill x11vnc 2>/dev/null
    sleep 1
    GEOM=$(cat "$VNC_GEOM_FILE" 2>/dev/null)
    [ -z "$GEOM" ] && GEOM="1024x600+0+0"
    nohup x11vnc -display :0 -clip "$GEOM" -noxdamage -repeat -shared -viewonly >/dev/null 2>&1 &
}

# ---------------- CONNECT SCREEN ----------------

connect_screen() {
    echo ""
    echo "=============================="
    echo " Screen Mode ($TARGET_MODE)"
    echo "=============================="
    echo "1) Left"
    echo "2) Right"
    echo "3) Mirror"
    echo "0) Cancel"
    echo ""

    read -p "Choose: " mode
    [ "$mode" = "0" ] && return

    VIRTUAL="HDMI-0"
    REF="DP-0"

    if [ "$TARGET_MODE" = "PC" ]; then
        # --------- PC MODE (SSH) ---------
        RES_WIDTH=1024
        RES_HEIGHT=600
        MODE_NAME="1024x600_60.00"
        MODELINE="49.00 1024 1064 1168 1312 600 603 613 624 -hsync +vsync"

        # Remove any stale custom mode (added earlier with wrong timings),
        # otherwise --newmode fails silently and the old mode stays active.
        xrandr --output "$VIRTUAL" --mode 1024x768 2>/dev/null
        xrandr --delmode "$VIRTUAL" "$MODE_NAME" 2>/dev/null
        xrandr --rmmode "$MODE_NAME" 2>/dev/null

        xrandr --newmode "$MODE_NAME" $MODELINE 2>/dev/null
        xrandr --addmode "$VIRTUAL" "$MODE_NAME" 2>/dev/null

        case "$mode" in
            1)
                echo "→ LEFT"
                xrandr --output "$VIRTUAL" --mode "$MODE_NAME" --left-of "$REF"
                xrandr --output "$REF" --primary
                update_vnc_geometry "$VIRTUAL" "${RES_WIDTH}x${RES_HEIGHT}"
                ;;
            2)
                echo "→ RIGHT"
                xrandr --output "$VIRTUAL" --mode "$MODE_NAME" --right-of "$REF"
                xrandr --output "$REF" --primary
                update_vnc_geometry "$VIRTUAL" "${RES_WIDTH}x${RES_HEIGHT}"
                ;;
            3)
                echo "→ MIRROR"
                xrandr --output "$VIRTUAL" --mode "$MODE_NAME" --same-as "$REF"
                xrandr --output "$REF" --primary
                update_vnc_geometry "$VIRTUAL" "${RES_WIDTH}x${RES_HEIGHT}"
                ;;
            *)
                echo "Invalid mode"
                return
                ;;
        esac

        restart_x11vnc

        echo "🛑 Killing existing remote VNC viewer sessions..."
        sshpass -p "$SSH_PASS" ssh -o StrictHostKeyChecking=no "$SSH_TARGET" "pkill -x vnc_viewer_fast 2>/dev/null"
        
        echo "🚀 Connecting to PC via SSH (Foreground)..."
        sshpass -p "$SSH_PASS" ssh -o StrictHostKeyChecking=no "$SSH_TARGET" "SDL_VIDEODRIVER=kmsdrm SDL_RENDER_VSYNC=0 vnc_viewer_fast ${RICE_VNC_HOST:-localhost}:5900"
        return
    else
        # --------- TABLET MODE (ADB) ---------
        RES_WIDTH=1280
        RES_HEIGHT=800
        MODE_NAME="1280x800_60.00"
        MODELINE="83.50 1280 1352 1480 1680 800 803 809 831 -hsync +vsync"

        usb_on
        IP=$(ensure_usb_tether)

        if [ -z "$IP" ]; then
            echo "❌ No USB IP"
            return
        fi

        echo "Using: $IP:5900"

        $ADB shell am force-stop com.gaurav.avnc
        sleep 1

        $ADB shell am start -n com.gaurav.avnc/.UriReceiverActivity \
            -d "vnc://$IP:5900"

        # ---------------- XRANDR FOR TABLET ----------------

        xrandr --newmode "$MODE_NAME" $MODELINE 2>/dev/null
        xrandr --addmode "$VIRTUAL" "$MODE_NAME" 2>/dev/null

        case "$mode" in
            1)
                echo "→ LEFT"
                xrandr --output "$VIRTUAL" --mode "$MODE_NAME" --left-of "$REF"
                xrandr --output "$REF" --primary
                update_vnc_geometry "$VIRTUAL" "${RES_WIDTH}x${RES_HEIGHT}"
                ;;
            2)
                echo "→ RIGHT"
                xrandr --output "$VIRTUAL" --mode "$MODE_NAME" --right-of "$REF"
                xrandr --output "$REF" --primary
                update_vnc_geometry "$VIRTUAL" "${RES_WIDTH}x${RES_HEIGHT}"
                ;;
            3)
                echo "→ MIRROR"
                xrandr --output "$VIRTUAL" --mode "$MODE_NAME" --same-as "$REF"
                xrandr --output "$REF" --primary
                update_vnc_geometry "$VIRTUAL" "${RES_WIDTH}x${RES_HEIGHT}"
                ;;
            *)
                echo "Invalid"
                ;;
        esac
    fi
}

# ---------------- MENU ----------------

menu() {
    echo ""
    echo "======================"
    echo " Screen ($TARGET_MODE Mode)"
    echo "======================"
    echo "1) Scan WiFi"
    echo "2) Saved networks"
    echo "3) Connect WiFi"
    echo "4) Last WiFi"
    echo "5) WiFi OFF"
    echo "6) WiFi ON"
    echo "7) Brightness"
    echo "8) USB ON"
    echo "9) USB OFF"
    echo "10) Connect Screen"
    echo "0) Exit"
    echo ""

    read -p "Choose: " opt

    case $opt in
        1) wifi_scan ;;
        2) wifi_saved ;;
        3)
            read -p "SSID: " ssid
            read -p "Pass: " pass
            wifi_connect "$ssid" "$pass"
            ;;
        4) connect_last_wifi ;;
        5) wifi_disable ;;
        6) wifi_enable ;;
        7)
            read -p "Brightness: " b
            set_brightness "$b"
            ;;
        8) usb_on ;;
        9) usb_off ;;
        10) connect_screen ;;
        0) exit 0 ;;
        *) echo "Invalid" ;;
    esac
}

# ---------------- CLI ----------------

case "$1" in
    scan) wifi_scan ;;
    saved) wifi_saved ;;
    connect) shift; wifi_connect "$1" "$2" ;;
    last) connect_last_wifi ;;
    usb-on) usb_on ;;
    usb-off) usb_off ;;
    screen) connect_screen ;;
    brightness) set_brightness "$2" ;;
    menu|*) menu ;;
esac
