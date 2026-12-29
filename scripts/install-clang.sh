#!/bin/bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

# Installs Clang, its tools and libc++.
# Usage: install-clang.sh <major version>|trunk

set -euxo pipefail

version=$1
export DEBIAN_FRONTEND=noninteractive
retry=$(dirname "$0")/retry.sh

# Ubuntu 26.04 has the final releases of Clang 17-21. Newer versions come from
# apt.llvm.org, which builds snapshots of the release branches and of trunk.
if [[ ${version} == trunk || ${version} -ge 22 ]]; then
    suite=llvm-toolchain-resolute
    [[ ${version} == trunk ]] || suite+="-${version}"
    "${retry}" curl -fsSL https://apt.llvm.org/llvm-snapshot.gpg.key -o /etc/apt/keyrings/llvm.asc
    echo "deb [signed-by=/etc/apt/keyrings/llvm.asc] https://apt.llvm.org/resolute/ ${suite} main" \
        > /etc/apt/sources.list.d/llvm.list
fi
"${retry}" apt-get update --error-on=any

if [[ ${version} == trunk ]]; then
    # The trunk packages are named after the next major version.
    version=$(apt-cache pkgnames clang- | sed -nE 's/^clang-([0-9]+)$/\1/p' | sort -n | tail -1)
fi

"${retry}" apt-get install -y --no-install-recommends \
    "clang-${version}" "clang-format-${version}" "clang-tidy-${version}" \
    "clang-tools-${version}" "libc++-${version}-dev" "libc++abi-${version}-dev" \
    "libclang-rt-${version}-dev" "libomp-${version}-dev" "libunwind-${version}-dev" \
    "lld-${version}" "llvm-${version}"

# Before version 23, the libc++ packages list the sources of the std module
# relative to the wrong directory, which breaks import std.
modules_json=/usr/lib/$(uname -m)-linux-gnu/libc++.modules.json
if [[ -f ${modules_json} ]]; then
    sed -i "s|\"\.\./share/|\"/usr/lib/llvm-${version}/share/|" "${modules_json}"
fi

ln -s "/usr/lib/llvm-${version}"/bin/* /usr/local/bin/
ln -s clang /usr/local/bin/cc
ln -s clang++ /usr/local/bin/c++

rm -rf /var/lib/apt/lists/*
