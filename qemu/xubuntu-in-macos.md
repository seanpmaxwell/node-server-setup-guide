# Creating an Xubuntu VM in QEMU on macOS

QEMU is fast only when the guest OS matches your Mac's CPU architecture. In that case, macOS's Hypervisor framework (`hvf`) runs the guest at near-native speed. If they don't match, QEMU has to use software emulation (`tcg`), which can be 5-20x slower, and typing may lag by a second or more.

| Your Mac | Guest to install | Accelerator | Speed |
|---|---|---|---|
| Intel | x86-64 Xubuntu (amd64) | `hvf` | Near-native |
| Apple silicon (M1 and later) | ARM64 Ubuntu with the Xubuntu desktop (arm64) | `hvf` | Near-native |

> **AMD Hackintosh:** Apple's Hypervisor framework doesn't work on AMD CPUs, so `hvf` isn't available.

Check which Mac you have:

```bash
uname -m
```

`x86_64` means follow [Intel](#1-intel). `arm64` means follow [Apple silicon](#2-apple-silicon).

## Table of contents

1. [Intel](#1-intel)
2. [Apple silicon](#2-apple-silicon)
3. [Adjusting the VM's window size and sharpness](#3-adjusting-the-vms-window-size-and-sharpness)
4. [Sharing files and external media](#4-sharing-files-and-external-media)
5. [Troubleshooting](#5-troubleshooting)

<p align="center">· · ·</p>

## 1. Intel

### Step 1: Install QEMU

This requires [Homebrew](https://brew.sh).

```bash
brew install qemu
qemu-system-x86_64 --version
```

### Step 2: Make a work folder

Later commands use bare filenames, so run them all from this folder.

```bash
mkdir -p ~/xubuntu-vm && cd ~/xubuntu-vm
```

### Step 3: Download and verify the ISO

Download `xubuntu-26.10-desktop-amd64.iso` and the `SHA256SUMS` file from <https://cdimage.ubuntu.com/xubuntu/releases/26.10/release/>. Move both into `~/xubuntu-vm`, then verify:

```bash
shasum -a 256 -c SHA256SUMS --ignore-missing
```

You should see `OK` next to the ISO filename.

### Step 4: Create the virtual disk

```bash
qemu-img create -f qcow2 xubuntu.qcow2 30G
```

The file starts small and grows to about 10 GB or more after the install.

### Step 5: Boot the installer

Replace `<iso>` with your ISO's filename. Each `\` must be the last character on its line, with no trailing space.

```bash
qemu-system-x86_64 \
  -machine q35 \
  -accel hvf \
  -cpu host \
  -smp 4 -m 6144 \
  -drive file=xubuntu.qcow2,if=virtio,format=qcow2 \
  -cdrom <iso> -boot d \
  -device virtio-vga \
  -device qemu-xhci -device usb-kbd -device usb-tablet \
  -nic user,model=virtio-net-pci
```

`-accel hvf -cpu host` is the important part. It lets the VM run on your real CPU instead of an emulated one.

### Step 6: Install

1. On the live desktop, start **Install Xubuntu**.
2. Choose **Erase disk and install Xubuntu**. This only affects the empty virtual disk, not your Mac.
3. Create an account and wait for the install to finish.

Tips:

- If buttons are cut off, change the resolution in **Settings → Display**.
- `Ctrl+Option+G` releases the mouse from the VM window.

### Step 7: Shut down

Shut down from inside Xubuntu. I/O errors mentioning `sr0` or SquashFS after the virtual CD is ejected are harmless.

### Step 8: Snapshot and back up

With the VM shut down, save a restore point:

```bash
qemu-img snapshot -c fresh-install xubuntu.qcow2
qemu-img snapshot -l xubuntu.qcow2
```

Restore it later with:

```bash
qemu-img snapshot -a fresh-install xubuntu.qcow2
```

To back up to an external drive (APFS, exFAT or HFS+, not FAT32):

```bash
qemu-img convert -p -O qcow2 xubuntu.qcow2 /Volumes/<drive>/xubuntu-backup.qcow2
qemu-img check /Volumes/<drive>/xubuntu-backup.qcow2
```

The backup contains the disk's current state, but not its internal snapshots.

### Step 9: Boot the installed system

This is the Step 5 command without `-cdrom` and `-boot d`, plus clipboard sharing.

```bash
qemu-system-x86_64 \
  -machine q35 \
  -accel hvf \
  -cpu host \
  -smp 4 -m 6144 \
  -drive file=xubuntu.qcow2,if=virtio,format=qcow2 \
  -device virtio-vga \
  -device qemu-xhci -device usb-kbd -device usb-tablet \
  -nic user,model=virtio-net-pci \
  -chardev qemu-vdagent,id=vdagent,clipboard=on \
  -device virtio-serial-pci \
  -device virtserialport,chardev=vdagent,name=com.redhat.spice.0
```

For clipboard sharing to work, run `sudo apt install spice-vdagent` inside the VM and restart it.

> **Note:** Clipboard sharing lets the Mac and the VM see what you copy on either side, passwords included. If you don't want that, remove the last three lines (and the `\` after the `-nic` line).

### Step 10: Routine updates

For routine updates, I recommend [this script](https://github.com/seanpmaxwell/OS-n-Hardware/blob/main/linux/routine-update/routine-update--xubuntu-qemu.sh) because it includes safety measures geared toward VMs.

<p align="center">· · ·</p>

## 2. Apple silicon

Follow **Steps 1, 2, 4, 7 and 8 from [Intel](#1-intel)**. The only change is that in Step 1 you check the version with `qemu-system-aarch64 --version` (it's installed by the same `brew install qemu`). Steps 3, 5, 6, 9 and 10 are different and are covered below.

### Differences from Intel

| | Intel | Apple silicon |
|---|---|---|
| QEMU binary | `qemu-system-x86_64` | `qemu-system-aarch64` |
| ISO | amd64 | **arm64** |
| Machine | `q35` | `virt` |
| Firmware | automatic | UEFI file passed with `-bios` |
| GPU | `virtio-vga` | `virtio-gpu-pci` |

Check that the UEFI firmware file exists. This is the usual path for Homebrew on Apple silicon:

```bash
ls /opt/homebrew/share/qemu/edk2-aarch64-code.fd
```

### Step 3 (Apple silicon): Download and verify the ARM64 ISO

Xubuntu 26.10 has no arm64 desktop ISO, so install **Ubuntu Server for ARM** and add the Xubuntu desktop afterward (see [Step 6](#step-6-apple-silicon-install)).

Download `ubuntu-26.10-live-server-arm64.iso` (not the `+largemem` variant) and `SHA256SUMS` from <https://cdimage.ubuntu.com/releases/26.10/release/>. Move both into `~/xubuntu-vm`, then verify:

```bash
shasum -a 256 -c SHA256SUMS --ignore-missing
```

### Step 5 (Apple silicon): Boot the installer

Replace `<iso>` with your ISO's filename.

```bash
qemu-system-aarch64 \
  -machine virt,highmem=on \
  -accel hvf \
  -cpu host \
  -smp 4 -m 6144 \
  -bios /opt/homebrew/share/qemu/edk2-aarch64-code.fd \
  -drive file=xubuntu.qcow2,if=virtio,format=qcow2 \
  -drive file=<iso>,media=cdrom,if=virtio,readonly=on \
  -device virtio-gpu-pci \
  -device qemu-xhci -device usb-kbd -device usb-tablet \
  -nic user,model=virtio-net-pci
```

The first boot may show a black screen for a minute or two. That's normal.

### Step 6 (Apple silicon): Install

The Ubuntu Server installer is text-based. Accept the defaults, use the whole virtual disk, and skip the extra snap packages.

> **Can't see the bottom of a page?** Press the down arrow repeatedly, then press up once to select **Done**. On the server configuration page, which also has a **Reset** button, press up twice.

After the installer finishes, shut down the VM and boot it with the [Step 9 command](#step-9-apple-silicon-boot-the-installed-system) (which no longer includes the ISO). Log in and run:

```bash
sudo apt update
sudo apt install xubuntu-desktop
sudo reboot
```

The desktop downloads from the network, so this takes a while. If you're asked to choose a display manager, pick **lightdm**.

Don't skip this step: without `xubuntu-desktop`, the VM is terminal-only.

### Step 9 (Apple silicon): Boot the installed system

Change `xres` and `yres` to set the screen size.

```bash
qemu-system-aarch64 \
  -machine virt,highmem=on \
  -accel hvf \
  -cpu host \
  -smp 4 -m 6144 \
  -bios /opt/homebrew/share/qemu/edk2-aarch64-code.fd \
  -drive file=xubuntu.qcow2,if=virtio,format=qcow2 \
  -device virtio-gpu-pci,xres=1280,yres=720 \
  -device qemu-xhci -device usb-kbd -device usb-tablet \
  -nic user,model=virtio-net-pci \
  -chardev qemu-vdagent,id=vdagent,clipboard=on \
  -device virtio-serial-pci \
  -device virtserialport,chardev=vdagent,name=com.redhat.spice.0
```

Clipboard setup and its caveat are the same as in [Intel Step 9](#step-9-boot-the-installed-system).

### Step 10 (Apple silicon): Expand the disk and update

By default, the Ubuntu Server installer leaves part of the disk unallocated. To use all of it, run this inside the VM (no reboot needed):

```bash
sudo lvextend -r -l +100%FREE /dev/ubuntu-vg/ubuntu-lv
df -h /
```

For routine updates, see [Intel Step 10](#step-10-routine-updates).

<p align="center">· · ·</p>

## 3. Adjusting the VM's window size and sharpness

If the VM's resolution is very different from your monitor's, its contents can look ugly. To fix this, set the resolution in the boot command and, if needed, in Xubuntu.

### Set the resolution in the boot command

In your Step 9 command, replace the GPU line with these two lines, using your own width and height.

Apple silicon:

```bash
  -device virtio-gpu-pci,xres=1280,yres=720 \
  -display cocoa,zoom-to-fit=on,zoom-interpolation=on \
```

Intel:

```bash
  -device virtio-vga,xres=1280,yres=720 \
  -display cocoa,zoom-to-fit=on,zoom-interpolation=on \
```

Boot the VM. If Xubuntu already uses the new resolution, you're done.

### Set the resolution in Xubuntu

If your resolution isn't applied or listed in **Settings → Display**, add it from a terminal on the Xubuntu desktop.

**1. Find your display's name:**

```bash
xrandr
```

Look for the line that says `connected`. In a QEMU VM, it's usually `Virtual-1`.

**2. Generate the timing line** using the same width and height as in the boot command:

```bash
cvt 1280 720 60
```

**3. Add and apply the mode.** Paste everything after `Modeline` into the first command, and use the same mode name in the other two. For 1280x720:

```bash
xrandr --newmode "1280x720_60.00" 74.50 1280 1344 1472 1664 720 723 728 748 -hsync +vsync
xrandr --addmode Virtual-1 "1280x720_60.00"
xrandr --output Virtual-1 --mode "1280x720_60.00"
```

`cvt` may round the width to a multiple of 8, so use the exact mode name it prints.

The screen should switch right away. To go back to the default resolution:

```bash
xrandr --output Virtual-1 --auto
```

**4. Make it permanent.** The change lasts only until you log out. To keep it, save the commands in `~/.xprofile`, replacing the numbers with your own. This overwrites any existing `~/.xprofile` (a fresh install usually doesn't have one).

```bash
cat > ~/.xprofile <<'EOF'
xrandr --newmode "1280x720_60.00" 74.50 1280 1344 1472 1664 720 723 728 748 -hsync +vsync
xrandr --addmode Virtual-1 "1280x720_60.00"
xrandr --output Virtual-1 --mode "1280x720_60.00"
EOF
```

Xfce's saved display settings can override this. In that case, run the commands at login from **Settings → Session and Startup → Application Autostart**.

If `xrandr` reports that it can't open the display, you're probably at a text console or in an SSH session.

<p align="center">· · ·</p>

## 4. Sharing files and external media

### 4.a Creating a shared folder

If you only want to move files between the Mac and the VM, a shared folder is the easiest option.

On the Mac, create the folder before starting the VM:

```bash
mkdir -p ~/vmshare
```

Add this line to your QEMU command, above the last line:

```bash
  -virtfs local,path="<path-to-shared-folder>",mount_tag=share,security_model=mapped-xattr \
```

Then, in the VM:

```bash
sudo mkdir -p /mnt/share
sudo mount -t 9p -o trans=virtio share /mnt/share
```

Make sure to refresh the "File" browser under View -> Reload.

If you're having permission issues, here's a .command file that automatically grants everyone read access to the `./vmshare` folder so the VM can view files in there. Make it executable with `chmod +x ./vmshare` and if macOS says it can authorize it: Click done -> System Settings -> Privacy and Security (scroll to the bottom) -> Find the .command file and select "Open anyway" 

**share-vmshare.command**
```
#!/bin/bash
# Gives everyone read access to everything in the vmshare folder
# that sits next to this script.

target="$(cd "$(dirname "$0")" && pwd)/vmshare"

if [ ! -d "$target" ]; then
  echo "Folder not found: $target"
  echo "Put this file in the same folder that contains vmshare."
  exit 1
fi

# a+rX: read for all files, plus open (execute) permission for folders
if chmod -R a+rX "$target"; then
  echo "Done. Everyone can now read everything in $target"
else
  echo "Some items could not be changed (see the messages above)."
  exit 1
fi
```

Both sides can then use the folder while the VM is running. If you get permission errors in the VM, use `sudo`.

### 4.b Connecting external media (e.g. a thumb drive)

QEMU doesn't pass the Mac's devices to the VM automatically; `qemu-xhci` only gives the VM a USB controller for its virtual keyboard and tablet. On macOS, the most reliable approach is to hand the drive to the VM as a raw disk.

**1. Find the drive** (on the Mac):

```bash
diskutil list external physical
```

Note its identifier, for example `/dev/disk4`. Check the size and name carefully, because the VM gets full write access to that disk.

**2. Unmount it (don't eject it) and give your user access:**

```bash
diskutil unmountDisk /dev/disk4
sudo chown "$USER" /dev/disk4 /dev/rdisk4
```

**3. Shut down the VM and add these two lines** to your command, after the `-device qemu-xhci ...` line:

```bash
  -drive if=none,id=stick,format=raw,file=/dev/rdisk4 \
  -device usb-storage,drive=stick,id=usbdisk \
```

**4. Start the VM and mount the drive** (in the VM):

```bash
lsblk
sudo mount /dev/sda1 /mnt   # use the name lsblk shows
```

When you're done, unmount it in the VM (`sudo umount /mnt`), shut down the VM, then run `diskutil eject /dev/disk4` on the Mac.

If something goes wrong:

- **"Permission denied":** run the whole QEMU command with `sudo`.
- **"Resource busy":** macOS has mounted the drive again, so rerun `diskutil unmountDisk`.
- **After replugging:** the disk number can change, so check it again and repeat step 2.

QEMU can also pass through the USB device itself (`-device usb-host,vendorid=...,productid=...`). For storage devices on macOS, this often fails because the system's own driver holds on to the device, so I recommend the raw disk method.

Use a filesystem both systems can read and write, such as exFAT. macOS can't read ext4 without extra software.

### 4.c Using a microSD card

The same steps work, because macOS treats a microSD card as just another disk. The only difference is in finding it:

- **USB card reader:** `diskutil list external physical` should show it.
- **Built-in SD slot:** macOS may list the card as *internal*, so run `diskutil list` instead and identify it by size and name. Be extra careful, since your Mac's own drive is in that list too.

Use your card's number in place of `disk4`. Pass the whole disk (`/dev/rdisk4`), not a partition (`/dev/rdisk4s1`).

The VM sees the card as a USB drive, so it will probably show up as `/dev/sda` rather than `/dev/mmcblk0`. If it mounts read-only and you're using a full-size SD adapter, check that the adapter's lock switch is off.

### 4.d Moving a drive or card without shutting down

This works if the device was added with an ID (`id=usbdisk` in 4.b, step 3). Unmounting inside the VM isn't enough, because the VM still has the disk attached. The Mac and the VM must never use it at the same time, or it can be corrupted.

**VM → Mac**

1. In the VM: `sudo umount /mnt`
2. In the QEMU window, open **View → compatmonitor0** and type `device_del usbdisk`
3. On the Mac: `diskutil mountDisk /dev/disk4`

**Mac → VM**

1. On the Mac: `diskutil unmountDisk /dev/disk4` (if you replugged it, also repeat the `chown` command)
2. In the QEMU monitor:
   ```
   drive_add 0 if=none,id=stick,format=raw,file=/dev/rdisk4
   device_add usb-storage,drive=stick,id=usbdisk
   ```
3. In the VM, check the name with `lsblk` and mount it again.

<p align="center">· · ·</p>

## 5. Troubleshooting

| Problem | Fix |
|---|---|
| `Could not open ...` | Check the filename, and make sure you're in the work folder (`cd ~/xubuntu-vm`). |
| Typing still lags | Check that you used `-accel hvf`, not `tcg`, and that the guest architecture matches your Mac (`uname -m`). |
| `hvf` fails to start | Update macOS and QEMU (`brew upgrade qemu`). |
| `Could not load firmware` (Apple silicon) | Fix the `-bios` path. Find the file with `ls $(brew --prefix)/share/qemu \| grep edk2`. |
| Installer stalls | Retry with a fresh disk, or raise the memory to `-m 8192` if your Mac has 16 GB or more. |
| VM boots back into the installer | You're still using the Step 5 command. Use the Step 9 command. |
| `unknown option` or odd parse errors | Look for a space or comment after a `\`. Each `\` must end its line. |
