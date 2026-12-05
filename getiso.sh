#!/bin/bash

# Ubuntu series that currently have daily builds on cdimage.ubuntu.com
# Format: "codename:version:status"
SUPPORTED_SERIES=(
	"tenacious:27.04:development"
	"stonking:26.10:supported"
	"resolute:26.04 LTS:supported"
	"noble:24.04 LTS:supported"
	"jammy:22.04 LTS:supported"
)

# Default to the current development series
SERIES="tenacious"
TYPE="desktop"
ARCH="amd64"
FLAVOURS=("ubuntu")
DEST=""
CDIMAGE="https://cdimage.ubuntu.com"

if [ ! -f settings.conf ]; then
	echo "No settings.conf found! Look at settings-example.conf for instructions."
else
	source settings.conf
fi

function list_series() {
	printf "%-12s %-11s %s\n" "Codename" "Version" "Status"
	for s in "${SUPPORTED_SERIES[@]}"; do
		IFS=":" read -r name version status <<< "$s"
		printf "%-12s %-11s %s\n" "$name" "$version" "$status"
	done
}

function check_series() {
	for s in "${SUPPORTED_SERIES[@]}"; do
		[[ "${s%%:*}" == "$SERIES" ]] && return
	done
	echo "WARNING: '$SERIES' is not in the list of supported series. Trying anyway."
	echo "         Use './getiso.sh --list' to see supported series."
}

function base_url() {
	echo "$CDIMAGE/$1/$SERIES/daily-live/current"
}

function download() {
	# Error handling if known flavour
	if [[ ! " ${FLAVOURS[*]} " =~ " $1 " ]]; then
		echo "ERROR: $1 is not in FLAVOURS"
		return
	fi
	url="$(base_url "$1")/$SERIES-$TYPE-$ARCH.iso"
	# Not every flavour builds every series/arch, so check it exists first
	if ! wget -q --spider "$url.zsync"; then
		echo "[Skipping] $1: no $SERIES $TYPE $ARCH daily build at $url"
		return
	fi
	mkdir -p "$DEST$1"
	cd "$DEST$1" || exit
	echo "[Downloading] $url"
	zsync "$url.zsync"
	rm -f ./*.zs-old
	cd - > /dev/null || exit
}

function info() {
	tmp=$(mktemp)
	# get remote list file (wget keeps the server's modified date)
	if wget -q "$(base_url "$1")/$SERIES-$TYPE-$ARCH.list" -O "$tmp"; then
		mr=$(stat -c %y "$tmp")
		mr=${mr:0:10}
	else
		mr="None"
	fi
	# get modified date of local file
	if [ -f "$DEST$1/$SERIES-$TYPE-$ARCH.iso" ]; then
		ml=$(stat -c %y "$DEST$1/$SERIES-$TYPE-$ARCH.iso")
		# get first 10 characters of date YYYY-MM-DD
		ml=${ml:0:10}
	else
		ml="Missing"
	fi
	printf "%14s %11s %11s\n" "$1" "$ml" "$mr"
	rm -f "$tmp"
}

# Options
while [ $# -gt 0 ]; do
	case "$1" in
		--list)
			list_series
			exit
			;;
		--series|-s)
			SERIES="$2"
			shift 2
			;;
		--info)
			check_series
			printf "%25s\n" "Set to: ${SERIES}"
			printf "%14s %11s %11s\n" "Flavour" "Local" "Remote"
			for d in "${FLAVOURS[@]}"; do
				info "$d"
			done
			exit
			;;
		*)
			break
			;;
	esac
done

# Check to see if zsync is installed, if not, install it.
if ! dpkg-query -W -f='${Status}' zsync 2> /dev/null | grep -q "ok installed"; then sudo apt install zsync; fi

check_series

# all flavours
if [ $# == 0 ]; then
	for d in "${FLAVOURS[@]}"; do
		download "$d"
	done
fi

# select flavours
while [ $# -gt 0 ]; do
	download "$1"
	shift
done
