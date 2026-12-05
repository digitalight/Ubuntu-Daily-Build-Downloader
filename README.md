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

Extra script for copying the downloaded iso's to an Easy2Boot drive.

It labels the iso's with the flavour and date modified for easy identification. You can also select to copy select flavours.

Please modify the E2B_DRIVE variable in the script to the path of your drive.
## About

Written by digitalight (Mike Glover)

Inspired by Alan Pope ubuntu testing youtube videos.
