# MajlisOS

_**MajlisOS**_ (_Arabic:_ مَجْلِس, _IPA:_ [ˈmæd͡ʒ.lɪs] — a traditional Arabic living room dedicated for socializing, hosting guests, and relaxing) is my personal [bootc](https://docs.fedoraproject.org/en-US/bootc/) operating system made for my Home Theatre PC to smartify a dumb TV, or replace the OS of a smart TV with a Linux-based experience that's TV-friendly.

## OS Environment

[Plasma BigScreen](https://plasma-bigscreen.org/) is the default desktop environment combined with [Waydroid Android TV](https://github.com/WayDroid-ATV/waydroid-androidtv-builds) for a native Google TV experience with Widevine L3 support.

Proprietary codecs are pre-installed, as well as a wide variety of firmwares, but I explicitly do not include the proprietary Nvidia drivers because I don't need them, and because it will complicate the boot process.

A set of apps are also pre-baked:
  - Steam — native
  - VacuumTube — flatpak (Flathub)
  - AntiMicrox — flatpak (Flathub)
  - Lutris — flatpak (Flathub)
  - Bottles — flatpak (Flathub)
  - Kodi — flatpak (Flathub)

## Builds

No release builds are available for now. You have to manually build it if you are interested in testing it.

I am using [BlueBuild](https://blue-build.org/) recipes to declaratively define the bootc image. As such the building steps are fairly easy:

1. Install Bluebuild CLI tool (or the OCI image, see [docs](https://github.com/blue-build/cli#installation))
2. Clone the project: `git clone https://github.com/bilal2453/majlisos`.
3. (Optional) Download the [Waydroid Android TV](https://github.com/WayDroid-ATV/waydroid-androidtv-builds/releases/latest) images and add them to `files/system/etc/waydroid-extra/images`.
4. Start build process inside the tree:
```bash
  # if you are using Podman/Docker, simply use the same arguments after the run command
  bluebuild build recipes/recipe.yml
```
5. Or alternatively, make sure bluebuild is in `/root/.local/bin/` and execute `sudo ./build/build.sh`, which will also automatically host a local registry for quick testing.

By default, the blueprint will generate a default `tv` user with the password `tv`, auto login should be enabled though.

### Making an image

After the you have the build, you can build a qcow2 image to be used in virtual machines or to be directly flashed into a disk, or alternatively an ISO image with Anaconda GUI installer (not recommended).

Note that by default I am using ext4 due to the hardware I am using (an HDD), you might want to use `btrfs` instead though.

#### qcow2

If you have `bluebuild` in the right path for `buid.sh`, you can skip the previous steps and directly use `./build/build-qcow2.sh`. Otherwise:

1. Simply execute the following command after the build:
```bash
  $ sudo image-builder build \
  --with-metrics \
  --blueprint ./build/blueprint.toml \
  --output-dir ./build/output \
  --bootc-ref localhost/majlisos:latest_linux_amd64 \
  --bootc-default-fs ext4 \
  qcow2
```
2. To flash it to a disk, first convert it into a raw image:
```bash
  qemu-img convert -O raw ./build/output/*.qcow2 ./build/output/majlisos.raw
```
3. Use `dd` to overwrite the disk manually with the image (make sure to replace `/dev/sdX` with your target, see `lsblk`):
```bash
sudo dd if=./build/output/majlisos.raw of=/dev/sdX bs=4M status=progress conv=fsync
```

Alternatively, you can combine the conversion and flashing into one step (which skips writing the raw image locally):
```bash
qemu-img convert -O raw ./build/output/*.qcow2 - | sudo dd of=/dev/sdX bs=4M status=progress conv=fsync
```

## To-do

- [ ] — Move user-specific configuration into a dynamic service.
  - [ ] — Generate `autologin.conf` on first login.
- [ ] — Add and configure `zswap` instead of the default disabled zram Fedora generator.
- [ ] — Steamio services (probably in Android)
- [ ] — Give up default user/password for something else?

## AI Usage

**No** AI has been involved in writing the actual recipes, scripts or config, but it has been used extensively to research the topic and plan for the key features, as well as for debugging.

## License

Apache License 2.0
