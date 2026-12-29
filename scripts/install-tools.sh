#!/bin/bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

# Installs everything the images have in common, apart from the compiler.
# Usage: install-tools.sh <cmake version>

set -euxo pipefail

cmake_version=$1
export DEBIAN_FRONTEND=noninteractive
retry=$(dirname "$0")/retry.sh

"${retry}" apt-get update --error-on=any
"${retry}" apt-get install -y --no-install-recommends \
    autoconf automake binutils bison bzip2 ca-certificates curl file flex git gnupg jq \
    libc6-dev libtool make ninja-build openssh-client patch perl pkg-config procps \
    python3 python3-venv rsync tzdata unzip wget xz-utils zip

# Kitware's own binaries, so that a new CMake release can be used immediately.
"${retry}" curl -fsSL -o /tmp/cmake.tar.gz \
    "https://github.com/Kitware/CMake/releases/download/v${cmake_version}/cmake-${cmake_version}-linux-$(uname -m).tar.gz"
tar -xzf /tmp/cmake.tar.gz -C /usr/local --strip-components=1 --exclude='*/doc' --exclude='*/man'
rm /tmp/cmake.tar.gz

# Ubuntu's gcovr is too old for the options that the coverage job uses.
python3 -m venv /opt/gcovr
"${retry}" /opt/gcovr/bin/pip install --no-cache-dir gcovr
ln -s /opt/gcovr/bin/gcovr /usr/local/bin/gcovr

"${retry}" git clone --depth 1 https://github.com/microsoft/vcpkg.git /opt/vcpkg
"${retry}" /opt/vcpkg/bootstrap-vcpkg.sh -disableMetrics
ln -s /opt/vcpkg/vcpkg /usr/local/bin/vcpkg

rm -rf /var/lib/apt/lists/*
