# This script sets up a keepalive mechanism for Bluetooth speakers that tend to power off due to inactivity.
# It installs necessary dependencies, generates a high-frequency tone, creates a keepalive script,
# and sets up a Systemd service to run the script in the background.

#!/bin/bash
# 1. Create the directory
INSTALL_DIR="$HOME/bt-keepalive-fix"
mkdir -p "$INSTALL_DIR"
cd "$INSTALL_DIR"

echo "Step 1/4: Installing dependencies..."
sudo apt update && sudo apt install -y sox pulseaudio-utils

echo "Step 2/4: Generating 19kHz keepalive tone..."
# Generates 1 hour of 19kHz sine wave
sox -n -r 44100 -c 2 bt-keepalive.wav synth 3600 sine 19000 vol 0.02

echo "Step 3/4: Creating the keepalive script..."
cat << 'EOF' > bt-keepalive.sh
#!/bin/bash

# Configuration - Replace these with your device's MAC address, sink name, and the path to the keepalive sound
DEVICE_MAC="MAC_ADDRESS_OF_YOUR_BLUETOOTH_DEVICE"
SINK="YOUR_PULSEAUDIO_SINK_NAME"

KEEPALIVE="$HOME/bt-keepalive-fix/bt-keepalive.wav"

while true; do
    CONNECTED=$(bluetoothctl info "$DEVICE_MAC" 2>/dev/null | grep -c "Connected: yes")

    if [ "$CONNECTED" -eq 1 ]; then
        RUNNING=$(pactl list sink-inputs short | wc -l)

        if [ "$RUNNING" -eq 0 ]; then
            if ! pgrep -f "paplay $KEEPALIVE" >/dev/null; then
                pactl set-sink-volume "$SINK" 1%
                while true; do
                    paplay "$KEEPALIVE"
                done &
            fi
        else
            pkill -f "paplay $KEEPALIVE"
        fi
    else
        pkill -f "paplay $KEEPALIVE"
    fi

    sleep 10
done
EOF

chmod +x bt-keepalive.sh

echo "Step 4/4: Setting up Systemd Service..."
mkdir -p ~/.config/systemd/user/

cat << EOF > ~/.config/systemd/user/bt-keepalive.service
[Unit]
Description=Bluetooth Speaker Keepalive (Boat Stone 350)
After=pipewire.service bluetooth.service
Wants=bluetooth.service

[Service]
ExecStart=$HOME/bt-keepalive-fix/bt-keepalive.sh
Restart=always
RestartSec=5

[Install]
WantedBy=default.target
EOF

# Reload and Start
systemctl --user daemon-reload
systemctl --user enable bt-keepalive.service
systemctl --user start bt-keepalive.service

echo "-------------------------------------------------------"
echo "SETUP COMPLETE!"
echo "Your speaker should no longer power off."
echo "Directory: $INSTALL_DIR"
echo "Service Status: systemctl --user status bt-keepalive.service"
echo "-------------------------------------------------------"