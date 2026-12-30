#!/bin/bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

# Installs everything the images have in common, apart from the compiler.
# Usage: install-tools.sh <cmake version>

set -euxo pipefail

cmake_version=$1
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y --no-install-recommends \
    autoconf automake binutils bison bzip2 ca-certificates curl file flex git gnupg jq \
    libc6-dev libtool make ninja-build openssh-client patch perl pkg-config procps \
    python3 python3-venv rsync tzdata unzip wget xz-utils zip

# GitHub runs the steps of container jobs with sh, and some workflows use Bash syntax there.
ln -sf bash /bin/sh

# Kitware's own binaries, so that a new CMake release can be used immediately.
curl -fsSL --retry 3 \
    "https://github.com/Kitware/CMake/releases/download/v${cmake_version}/cmake-${cmake_version}-linux-$(uname -m).tar.gz" |
    tar -xz -C /usr/local --strip-components=1 --exclude='*/doc' --exclude='*/man'

# Ubuntu's gcovr is too old for the options that the coverage job uses.
python3 -m venv /opt/gcovr
/opt/gcovr/bin/pip install --no-cache-dir gcovr
ln -s /opt/gcovr/bin/gcovr /usr/local/bin/gcovr

git clone --depth 1 https://github.com/microsoft/vcpkg.git /opt/vcpkg
/opt/vcpkg/bootstrap-vcpkg.sh -disableMetrics
ln -s /opt/vcpkg/vcpkg /usr/local/bin/vcpkg

rm -rf /var/lib/apt/lists/*
