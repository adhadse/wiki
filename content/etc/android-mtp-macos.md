# Mount an Android phone in Finder (macOS, MTP)
Notes on getting a Samsung Galaxy S25 Ultra to show up as a normal volume in Finder on an Apple Silicon Mac, and to mount itself whenever it is plugged in[^1].

[^1]: Created on December 6, 2026. Tested on macOS 27 (Apple Silicon), macFUSE 5.5.0, libmtp 1.1.23, Samsung SM-S938B.

macOS has no built-in support for MTP, the protocol Android uses over USB. The approach here is to expose the phone through a FUSE filesystem (`mtpfs`, built on `libmtp`) that runs on top of macFUSE, then have a small `launchd` agent mount and unmount it automatically.

!!!info Why not an app?

    Apps such as MacDroid, OpenMTP and the old Android File Transfer also work, but MacDroid's Finder mount may need a paid license, and in my case it sat on "Not connected". This setup is free and scriptable.

## How it fits together

| Piece | Role |
| --- | --- |
| macFUSE (FSKit backend) | Lets a user-space program provide a filesystem. The FSKit backend needs no kernel extension. |
| `libmtp` | Talks MTP to the phone over USB. |
| `mtpfs` | FUSE driver that maps MTP storage to folders ([roryok/mtpfs](https://github.com/roryok/mtpfs), experimental). |
| `automount.sh` | Polls for the phone, mounts it at `~/Android-S25`, unmounts when it is unplugged. |
| `launchd` agent | Starts `automount.sh` at login and restarts it if it stops. |

## Prerequisites on the phone and the Mac

1. **Phone**: unlock it, then pull down the notification shade, tap the USB notification and choose **File transfer**. Keep the screen unlocked; Samsung hides storage while locked.
2. **Mac, accessory permission**: in System Settings, Privacy & Security, set **Allow accessories to connect** so the phone is allowed (for example *Always*), then replug.

!!!warning Symptom of a missing accessory permission

    `ioreg` lists the phone as `SAMSUNG_Android`, but with `!registered, !matched` and no USB interfaces, and `libusb` or `mtp-detect` find no device. Allowing the accessory and replugging fixes it, and the node then shows `registered, matched`.

## Install

```sh
brew install libmtp pkg-config
brew install --cask macfuse        # asks for your password
```

Build the driver. The repository ships a prebuilt `mtpfs` binary, so run `make clean` to make sure you build from source rather than trusting it.

```sh
mkdir -p ~/android-mtp && cd ~/android-mtp
git clone https://github.com/roryok/mtpfs.git src
make -C src clean && make -C src
mkdir -p ~/Android-S25
```

### Enable the macFUSE file system extension

Open System Settings, General, Login Items & Extensions, File System Extensions, and switch **macFUSE** on.

If it is missing or the toggle will not move:

```sh
A=/Library/Filesystems/macfuse.fs/Contents/Resources/macfuse.app
for e in $A/Contents/Extensions/*.appex; do pluginkit -a "$e"; done
pluginkit -e use -i io.macfuse.app.fsmodule.macfuse
pluginkit -e use -i io.macfuse.app.fsmodule.macfuse-local
```

In my case the toggle still would not switch until after a **reboot**; after restarting it turned on. Until it is enabled, mounting fails with `File system extension not enabled`.

## Apple's camera daemon blocks libmtp

Symptoms: `mtp-detect` prints `libusb_claim_interface() = -3` and `LIBMTP PANIC: Unable to initialize device`, or `failed to open session`.

The cause is `ptpcamerad` (Apple's Image Capture helper). It claims the phone's PTP/MTP interface and respawns immediately after being killed. The workaround is to keep killing it while you connect:

```sh
(for i in $(seq 1 200); do pkill -9 ptpcamerad 2>/dev/null; sleep 0.1; done) &
mtp-detect | grep -E "StorageDescription|MaxCapacity"
```

Once `mtpfs` holds the interface, the daemon can no longer take it. Replugging the phone gives a clean state if an earlier attempt left an MTP session open.

## Check it by hand

Before automating, confirm the pieces work:

```sh
ioreg -p IOUSB -l -w0 | grep "SAMSUNG_Android@"   # must say "registered, matched"
mtp-detect | grep -E "Model|StorageDescription"     # should list "Internal storage"
cd ~/android-mtp
src/mtpfs ~/Android-S25 -s -f -o noappledouble,backend=fskit,local,volname="Galaxy S25 Ultra"
```

In another terminal `ls ~/Android-S25` should show `Internal storage`. Press Ctrl-C in the first terminal to unmount.

Options used:

- `-s` single-threaded, `-f` foreground (keeps logs visible).
- `noappledouble` stops Finder writing `._*` files onto the phone.
- `backend=fskit` selects the user-space FSKit backend instead of the kernel extension.
- `local` makes macOS treat it as a local volume, so Finder shows and ejects it normally.

## Auto-mount script

Save as `~/android-mtp/automount.sh` and `chmod +x` it.

```bash
#!/bin/bash
# Mounts the Samsung phone (MTP) at ~/Android-S25 whenever it is plugged in; unmounts when unplugged.
MP="$HOME/Android-S25"
BIN="$HOME/android-mtp/src/mtpfs"
LOG="$HOME/android-mtp/automount.log"
PHONE_NAME="SAMSUNG_Android"
OPTS="noappledouble,backend=fskit,local,volname=Galaxy S25 Ultra"

mkdir -p "$MP"
log() { echo "$(date '+%F %T') $*" >> "$LOG"; }
is_mounted() { mount | grep -q " on $MP "; }
phone_present() { ioreg -p IOUSB -l -w0 | grep -q "\"USB Product Name\" = \"$PHONE_NAME\""; }
suppress_ptp() { pkill -9 ptpcamerad 2>/dev/null; }

while true; do
  if phone_present; then
    if ! is_mounted; then
      log "phone detected, mounting"
      suppress_ptp; sleep 0.3; suppress_ptp
      "$BIN" "$MP" -s -f -o "$OPTS" >> "$LOG" 2>&1 &
      PID=$!
      for _ in $(seq 1 40); do
        suppress_ptp
        is_mounted && break
        kill -0 $PID 2>/dev/null || break
        sleep 0.5
      done
      if is_mounted; then log "mounted"; open "$MP" 2>/dev/null
      else log "mount failed (phone locked / not in File transfer mode?)"; kill $PID 2>/dev/null; sleep 10; fi
    fi
  elif is_mounted; then
    log "phone gone, unmounting"
    pkill mtpfs; diskutil unmount force "$MP" >> "$LOG" 2>&1
  fi
  sleep 3
done
```

`SAMSUNG_Android` is the USB product name; matching on it avoids confusing the phone with other Samsung USB devices such as a Samsung T7 SSD.

## Start it at login

Create `~/Library/LaunchAgents/com.adhadse.android-mtp.plist` (replace `/Users/you` with your home directory):

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>com.adhadse.android-mtp</string>
  <key>ProgramArguments</key><array><string>/Users/you/android-mtp/automount.sh</string></array>
  <key>EnvironmentVariables</key><dict><key>PATH</key><string>/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin</string></dict>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
</dict></plist>
```

Load it:

```sh
launchctl bootstrap "gui/$(id -u)" ~/Library/LaunchAgents/com.adhadse.android-mtp.plist
```

Plug in the phone (unlocked, File transfer). Within about 10 seconds `~/Android-S25/Internal storage` appears and Finder opens it. Progress and errors go to `~/android-mtp/automount.log`.

## Troubleshooting

| Symptom | Cause / fix |
| --- | --- |
| `ioreg` shows `!registered, !matched` | Allow the accessory in Privacy & Security, then replug. |
| `No raw devices found` | Same as above, or the phone is not in File transfer mode. |
| `libusb_claim_interface() = -3` | `ptpcamerad` has the interface. Kill it in a loop (see above) and replug if needed. |
| `Get Storage information failed` / `no storage is visible` | Phone is locked or a previous MTP session is stuck. Unlock and replug. |
| `File system extension not enabled` | Turn macFUSE on in File System Extensions; reboot first if the toggle will not move. |
| Mount process hangs with no output | Same cause: the FSKit extension is not enabled. |

## Limits

- `mtpfs` is experimental. Reading and copying files off the phone is the safe use; back up before writing to or deleting from it.
- Other tools that open the phone (MacDroid, OpenMTP, Image Capture) compete for the same USB interface. Quit them first.
- FSKit-backed volumes are slower than kernel-extension volumes.

## Remove

```sh
launchctl bootout "gui/$(id -u)/com.adhadse.android-mtp"
rm ~/Library/LaunchAgents/com.adhadse.android-mtp.plist
rm -r ~/android-mtp
brew uninstall --cask macfuse && brew uninstall libmtp
```
