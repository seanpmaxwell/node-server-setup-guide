# How to use this

## Initial setup

```sh
qemu-img create -f qcow2 win7-new.qcow2 40G

qemu-system-x86_64 -machine pc -accel kvm -cpu Nehalem -smp 4 -m 4G \
  -drive file=win7-new.qcow2,if=ide \
  -cdrom win7.iso -boot order=c,once=d \
  -vga std -usb -device usb-tablet \
  -nic none -display gtk
```

## Booting the image

Create a shareable ISO to be opened from withing windows:

```sh
genisoimage -J -r -o vmshare.iso vmshare
```

Boot the windows image and mount the share file:

```sh
qemu-system-x86_64 -machine pc -accel kvm -cpu Nehalem -smp 4 -m 8G \
  -drive file=win7.qcow2,if=ide \
  -cdrom vmshare.iso \
  -vga std -usb -device usb-tablet \
  -nic none -display gtk
```

Don't mount the share file:

```sh
qemu-system-x86_64 -machine pc -accel kvm -cpu Nehalem -smp 4 -m 8G \
  -drive file=win7.qcow2,if=ide \
  -cdrom win7.iso -boot order=c,once=d \
  -vga std -usb -device usb-tablet \
  -nic none -display gtk
```

## To create a snapshot

```sh
qemu-img snapshot -c clean-install win7.qcow2
qemu-img snapshot -l win7.qcow2      # confirm it's there
```

To rollback to a snapshot:

```sh
qemu-img snapshot -a clean-install win7-new.qcow2
```

## Clipboard Setup

Here's how, using SPICE. Shut Windows down first, and leave this off if you'll be running untrusted samples.

**1. On Debian**, install the extras and add the guest tools to your ISO:
```bash
sudo apt install qemu-system-modules-spice virt-viewer genisoimage wget
cd ~/win7
wget -P share https://www.spice-space.org/download/windows/spice-guest-tools/spice-guest-tools-latest.exe
genisoimage -J -r -o vmshare.iso share
```

**2. Start Windows** (still offline):
```bash
qemu-system-x86_64 -machine pc -accel kvm -cpu Nehalem -smp 4 -m 8G \
  -drive file=win7-new.qcow2,if=ide \
  -cdrom vmshare.iso \
  -vga std -usb -device usb-tablet \
  -nic none \
  -spice addr=127.0.0.1,port=5930,disable-ticketing=on \
  -device virtio-serial-pci \
  -chardev spicevmc,id=vdagent,name=vdagent \
  -device virtserialport,chardev=vdagent,name=com.redhat.spice.0 \
  -display none
```

**3. Open the screen** in a second terminal:
```bash
remote-viewer spice://127.0.0.1:5930
```

**4. In Windows**, run `spice-guest-tools-latest.exe` from the CD drive, then restart Windows.

From now on, use steps 2 and 3 to start it. To paste into the w64devkit terminal, right-click its title bar and choose **Edit → Paste**.

If copy and paste still doesn't work, tell me whether the installer showed any errors.
