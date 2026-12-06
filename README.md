# Ubuntu-Daily-Build-Downloader

## Information

Simple Shell script that will download the latest daily builds of the official ubuntu flavours

Uses zsync to effeciently download the changes to the file if already downloaded

## Requirements

 - zync required
 
    ```sudo apt install zsync```

## Installation

Before running getiso. Copy or rename ```settings-example.conf``` to ```settings.conf``` and edit to your liking.

For different versions and arch edit the following lines in your ```settings.conf```:
```
SERIES="tenacious"
TYPE="desktop"
ARCH="amd64"
```

### Supported series

| Codename    | Version   | Status      |
|-------------|-----------|-------------|
| `tenacious` | 27.04     | Development |
| `stonking`  | 26.10     | Supported   |
| `resolute`  | 26.04 LTS | Supported   |
| `noble`     | 24.04 LTS | Supported   |
| `jammy`     | 22.04 LTS | Supported (only the `ubuntu` flavour, as `amd64+intel-iot`) |

Not every flavour has a daily build for every series. Missing builds are skipped.

## Usage

```./getiso.sh```

Will create a folder for each flavour and download the iso into it.

### Select flavour download

Rather than downloading all of the flavour you can  add the flavour name to download that specific flavour eg.
```
./getiso.sh ubuntu kubuntu
```
to download only the ubuntu and kubuntu flavours.

### Select series

Override the `SERIES` in `settings.conf` for one run with `--series` (or `-s`):
```
./getiso.sh --series resolute ubuntu kubuntu
```

Use `./getiso.sh --list` to list the supported series.

### Info

To compare what version you have locally downloaded and what is avaliable on cdimages server. Use `./getiso.sh --info` (can be combined with `--series`)

### copy2usb

Copies the downloaded ISOs to a multiboot USB drive so you can boot any of them.

#### Setting up the USB drive (once)

Use [Ventoy](https://www.ventoy.net). Install it on the drive once and then
boot any ISO file copied onto it. There's nothing to extract or reconfigure
when you add or update ISOs.

1. Download Ventoy for Linux from https://www.ventoy.net/en/download.html
2. Run `sudo ./VentoyGUI.x86_64` (or `sudo sh Ventoy2Disk.sh -i /dev/sdX`) and
   install it on your USB drive. **This wipes the drive.**
3. Re-plug the drive. It mounts as `Ventoy`, and copy2usb finds it automatically.

If you use Easy2Boot, which is built on Ventoy, set `USB_DIR` (or the older
`E2B_DRIVE`) in `settings.conf` to the folder to copy to.

#### Usage

```
./copy2usb                    # choose ISOs from a menu
./copy2usb kubuntu ubuntu     # these flavours, every series downloaded
./copy2usb resolute           # every flavour, resolute only
./copy2usb ubuntu tenacious   # ubuntu tenacious only
./copy2usb --all              # everything downloaded
./copy2usb --status           # what's downloaded vs what's on the drive
./copy2usb --prune kubuntu    # copy kubuntu, remove every other daily ISO
./copy2usb --help             # all options (--dry-run, --yes, --dir, --keep-old)
```

- ISOs are named `<flavour>-<series>-<type>-<arch>_<date>.iso` on the drive,
  so the Ventoy menu shows what each one is and when it was built.
- Copies that are already up to date are skipped. When a newer build is copied,
  the older copy is removed (`--keep-old` keeps it).
- It checks there's enough space first. If there's only room once the old
  copies are gone, it deletes them before copying.
- Each ISO is copied under a temporary name and renamed when complete, so a
  half-copied ISO never appears in the boot menu.
- `--prune` only removes ISOs that copy2usb named, never other ISOs in the folder.
- The menu uses `whiptail` (installed on Ubuntu by default) and falls back to
  a numbered list without it.

## About

Written by digitalight (Mike Glover)

Inspired by Alan Pope ubuntu testing youtube videos.
