# Bluetooth Speaker Auto Power-Off Fix (Linux/Ubuntu)

A user-level workaround to prevent Bluetooth speakers from automatically powering off during inactivity on Linux.

## The Problem

- **Firmware Behavior:** Most of the speakers requires continuous real PCM audio frames. It ignores digital silence or standard Bluetooth keepalive packets.
- **Linux Behavior:** PulseAudio/PipeWire stops the audio stream when idle. After ~5 minutes of no stream, the speaker firmware triggers a shutdown.

## The Solution

This solution uses a background script that:

1.  **Monitors** the Bluetooth connection for a specific MAC address.
2.  **Generates** a 19 kHz tone (nearly inaudible to humans) that acts as "data" for the speaker.
3.  **Plays** the tone at 1% volume only when no other audio is detected.
4.  **Automatically pauses** the tone when you play music/videos to ensure zero interference.
5.  **Restarts** the tone as soon as your media stops.

---

## Direction to Run the code:

#### 1. Update configurations

To make this work for your specific speaker, you need your MAC address and Sink Name.

```bash
Find MAC Address:
Run bluetoothctl devices and locate your speaker.
```

```bash
Find Sink Name:
While the speaker is connected, run:

    pactl list sinks short | grep bluez
```

Update the DEVICE_MAC and SINK variables in keepalive-mechanism.sh.

#### 2. Navigate to your terminal

Copy/Paste the contents of **keepalive-mechanism.sh** file into the terminal after making changes as mentioned in STEP 1.

## What this script does:

- Creates a folder at ~/bt-keepalive-fix.
- Installs sox (required for the audio tone).
- Generates the .wav file exactly as specified in your overview.
- Writes the .sh script and handles the pactl logic.
- Registers the Service so it starts automatically every time you turn on your computer.

### How to verify it is working:

Run this command to see the service logs in real-time:

```bash
journalctl --user -u bt-keepalive.service -f
```

### How to uninstall:

If you ever want to remove this fix, just run:

```bash
systemctl --user stop bt-keepalive.service
systemctl --user disable bt-keepalive.service
rm -rf ~/bt-keepalive-fix
rm ~/.config/systemd/user/bt-keepalive.service
```

### Hope you found this useful !
