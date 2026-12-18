# MajlisOS

_**MajlisOS**_ (_Arabic:_ مَجْلِس, _IPA:_ [ˈmæd͡ʒ.lɪs] — a traditional Arabic living room dedicated for socializing, hosting guests, and relaxing) is a custom [bootc](https://docs.fedoraproject.org/en-US/bootc/) operating system based on Fedora dedicated for Home Theatre PC. Designed to smartify a dumb TV, or replace the standard TV OS with a TV-friendly Linux environment.

This is not really a standalone distribution, rather it's more of a preconfigured [fedora-bootc](https://quay.io/repository/fedora/fedora-bootc) image with some packages preinstalled.

## OS Environment

[Plasma BigScreen](https://plasma-bigscreen.org/) is the default desktop environment combined with [Waydroid Android TV](https://github.com/WayDroid-ATV/waydroid-androidtv-builds) for a native Google TV experience with Widevine L3 support.

Proprietary codecs are pre-installed, as well as a wide variety of firmwares, but I explicitly do not include the proprietary Nvidia drivers because I don't need them, and because it will complicate the boot process.

### Included Applications

A set of apps are also pre-baked:
| Name | Source | Category | Description |
| --- | --- | --- | --- |
| [Tailscale](https://tailscale.com/) | Native | Networking | Mesh-network for remotely administrating the system through SSH. |
| [Steam](https://store.steampowered.com/) | Native | Gaming | Game store for PCs. Preconfigured to run in Big Picture Mode. |
| [AntiMicrox](https://flathub.org/en-GB/apps/io.github.antimicrox.antimicrox) | Flatpak (Flathub) | Gaming | Adds gamepad controller mapping. |
| [Lutris](https://flathub.org/en-GB/apps/net.lutris.Lutris) | Flatpak (Flathub) | Gaming | Game launcher and manager for Wine and other runtime games. |
| [Bottles](https://flathub.org/en-GB/apps/com.usebottles.bottles) | Flatpak (Flathub) | Gaming | Game launcher and manager for Wine games. |
| [ProtonUp-Qt](https://flathub.org/en-GB/apps/net.davidotek.pupgui2) | Flatpak (Flathub) | Gaming | A manager for installing other Proton versions to Steam. |
| [Moonlight](https://flathub.org/en-GB/apps/com.moonlight_stream.Moonlight) | Flatpak (Flathub) | Gaming | A streaming client for the Sunshine server. |
| [Kodi](https://flathub.org/en-GB/apps/tv.kodi.Kodi) | Flatpak (Flathub) | Media | A general TV media app with a huge list of features. |
| [VacuumTube](https://flathub.org/en/apps/rocks.shy.VacuumTube) | Flatpak (Flathub) | Media | YouTube TV client, without ads. |
| [Stremio Services](https://flathub.org/en-GB/apps/com.stremio.Service) | Flatpak (Flathub) | Media | A web streaming service for various platforms. This is the backend server only. |
| [Jellyfin Desktop](https://flathub.org/en/apps/org.jellyfin.JellyfinDesktop) | Flatpak (Flathub) | Media | Jellyfin media client configured in TV mode. |

## Recipes

This repository provides two main [BlueBuild](https://blue-build.org/) recipes, the default-public `recipe.yml` you are advise to use if you want to test this on your own and a `personal.yml` which is intended for my personal machine setup. The personal recipe comes with UI & keyboard layout language set to Arabic, default timezone, my public SSH key baked in, and additional fonts.

## Builds

No release builds are available for now. You have to manually build it if you are interested in testing it.

I am using [BlueBuild](https://blue-build.org/) recipes to declaratively define the bootc image. As such the building steps are fairly easy:

1. Install Bluebuild CLI tool (or the OCI image, see [docs](https://github.com/blue-build/cli#installation))
2. Clone the project: `git clone https://github.com/bilal2453/majlisos`.
3. (Optional) Download the [Waydroid Android TV](https://github.com/WayDroid-ATV/waydroid-androidtv-builds/releases/latest) images and add them to `files/system/usr/share/waydroid-extra/images`. Waydroid will be automatically initialized when the images are detected.
4. Start build process inside the tree:
```bash
  # if you are using Podman/Docker, simply use the same arguments after the run command
  bluebuild build recipes/recipe.yml
```
5. Or alternatively execute `sudo ./build/build.sh`, which will also automatically host a local registry for quick testing.

By default, a default `tv` user with the password `tv` is created with Plasma auto-login enabled, `sudo` requires no password. SSH is enabled but requires a valid public key to be baked in the image (in `files/system/usr/share/majlisos/authorized_keys_admin`), which the default recipe does not do.

Note that if you were to use the personal recipe then that will include my personal public key by default, as such you are advised to fork the repository and replace it with your own key, unless you want me dropping a gift on your system xD.

### Making an image

After the build has been completed there are multiple ways to run it, you can create a qcow2 image for testing it in a virtual machine, or use the `bootc install` command to install it into a disk. Additionally you may also create a raw image and flash it directly onto a disk or create an Anaconda installer, from my experience those two options don't tend to work well, but your milage may vary.

The following instructions will use `ext4` for simplicity, but you may as well use `btrfs` and the image will initialize the Waydroid directory automatically with `chattr +C` to stop Copy on Write features.

#### qcow2

This should be used for QEMU virtual machines, useful for quick testing:

Execute this in the project tree:
```bash
$ sudo image-builder build \
--with-metrics \
--blueprint ./build/blueprint.toml \
--output-dir ./build/output \
--bootc-ref localhost/majlisos:latest \
--bootc-default-fs ext4 \
qcow2
```

After this is done, `bootc-majlis_os-44-qcow2-x86_64.qcow2` should be in `./build/output` ready to be used by qemu/virt manager/etc.

For example, this qemu command uses native virtualization with 4GiB of memory and graphics acceleration booting with a UEFI, the host network interface is available as `10.0.2.2`:
```bash
$ sudo qemu-system-x86_64 \
-enable-kvm \
-cpu host \
-m 4096 \
-smp $(nproc) \
-drive file=./build/output/bootc-majlis_os-44-qcow2-x86_64.qcow2,format=qcow2,if=virtio \
-drive if=pflash,format=raw,readonly=on,file=/usr/share/edk2/ovmf/OVMF_CODE.fd \
-netdev user,id=net0 \
-device virtio-net-pci,netdev=net0 \
-device virtio-vga-gl \
-display sdl,gl=on
```

Later on you don't have to rebuild this qcow2 image, instead you can simply execute bootc to upgrade it (if enough space is available):
```bash
# First upgrade, you might have to use switch first
$ sudo bootc switch 10.0.2.2:5000/majlisos:latest
# Later on, upgrade should work
$ sudo bootc upgrade
```
(assumes a registry is running on port 5000)

#### bootc install (recommended deployment)

If you are planning to install MajlisOS to a real disk, you should preferably use this approach to ensure that
A. the disk partitions are sized properly.
B. SELinux labels are created correctly.
C. Btrfs volumes aren't corrupted.


1. Ensure the drive you want to flash to is unmounted and ready, replace `sdX` with the real name:
```bash
$ lsblk
$ sudo umount /dev/sdX
```

2. Create a local registry and push the image
```bash
sudo podman run -d -p 5000:5000 --name local-registry registry:2 &> /dev/null
sudo podman tag localhost/majlisos:latest_linux_amd64 localhost:5000/majlisos:latest_linux_amd64
sudo podman push --tls-verify=false localhost:5000/majlisos:latest_linux_amd64
```

3. Start the installation, this will wipe the disk (you can pick btrfs if you need):
```bash
sudo bootc install to-disk --wipe --composefs-backend --filesystem ext4 --source-imgref docker://localhost:5000/majlisos:latest_linux_amd64 /dev/sdX
```
(make sure you use `sudo` with all of the podman/bootc commands, this ensures it's reading from the same containers storage)

## To-do

- [x] — Move user-specific configuration into a dynamic service.
  - [x] — Generate `autologin.conf` on first login.
- [x] — Replace `zram` with `zswap`?
- [x] — Stremio services (flathub).

## AI Usage

Most of the recipes, scripts or configs were written manually by me. AI has been used extensively though to research the topic and plan for the key features, as well as for debugging. Any files generated fully with AI were tagged as such inside the file itself including the model that was used to generate the file. Currently there are only `sshd-persistent-hostkey.service` & `modules/swapfile`.

## License

Apache License 2.0
