#!/bin/bash
set -e

# Example script to build SDL3 libs on Debian 13

SDL3_VER="release-3.4.10"
SDL3_TTF_VER="release-3.2.2"
SDL3_IMAGE_VER="release-3.4.6"
SDL3_MIXER_VER="release-3.2.4"

sudo apt-get update -qq
sudo apt-get install -y build-essential cmake ninja-build pkg-config wget \
	libluajit-5.1-dev zlib1g-dev \
	libx11-dev libxext-dev libxrandr-dev libxcursor-dev libxfixes-dev libxi-dev libxss-dev libxtst-dev \
	libxkbcommon-dev libwayland-dev libdecor-0-dev \
	libasound2-dev libpulse-dev libdbus-1-dev libudev-dev \
	libfreetype-dev libharfbuzz-dev \
	libpng-dev libjpeg-dev libwebp-dev libtiff-dev libgif-dev \
	libogg-dev libvorbis-dev libopusfile-dev libxmp-dev

# SDL3 libs: install path /usr/local
build() {
	name="$1"; tag="$2"; shift 2
	test -d "/tmp/$name" || git clone --depth 1 -b "$tag" "https://github.com/libsdl-org/$name.git" "/tmp/$name"
	cmake -S "/tmp/$name" -B "/tmp/$name/build" -G Ninja \
		-DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local "$@"
	cmake --build "/tmp/$name/build"
	sudo cmake --install "/tmp/$name/build"
	sudo ldconfig
}

build SDL "$SDL3_VER" -DSDL_TESTS=OFF -DSDL_EXAMPLES=OFF
build SDL_ttf "$SDL3_TTF_VER" -DSDLTTF_VENDORED=OFF -DSDLTTF_SAMPLES=OFF -DSDLTTF_PLUTOSVG=OFF
build SDL_image "$SDL3_IMAGE_VER" -DSDLIMAGE_VENDORED=OFF -DSDLIMAGE_SAMPLES=OFF -DSDLIMAGE_TESTS=OFF -DSDLIMAGE_AVIF=OFF -DSDLIMAGE_JXL=OFF -DSDLIMAGE_SVG=OFF
build SDL_mixer "$SDL3_MIXER_VER" -DSDLMIXER_VENDORED=OFF -DSDLMIXER_TESTS=OFF -DSDLMIXER_EXAMPLES=OFF -DSDLMIXER_GME=OFF -DSDLMIXER_MOD=ON -DSDLMIXER_MOD_XMP_SHARED=OFF -DSDLMIXER_MIDI=OFF -DSDLMIXER_WAVPACK=OFF -DSDLMIXER_FLAC_LIBFLAC=OFF
