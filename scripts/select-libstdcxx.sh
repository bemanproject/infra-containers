#!/bin/bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

# Sets the libstdc++ version that Clang uses by default, by writing Clang's
# configuration files. This selects the headers and the files used for linking;
# programs always load the newest libstdc++.so.6, which is backwards compatible.
# Usage: select-libstdcxx.sh <GCC major version>

set -euo pipefail
shopt -s nullglob

install_dirs=(/opt/gcc/"${1:-}"/lib/gcc/*/*/)
if [[ $# -ne 1 || ${#install_dirs[@]} -ne 1 ]]; then
    echo "usage: select-libstdcxx.sh <version>, where <version> is one of: $(ls -m /opt/gcc)" >&2
    exit 1
fi

# Clang looks for these files next to its real binary.
bin_dir=$(dirname "$(readlink -f "$(command -v clang++)")")
for driver in clang clang++; do
    echo "--gcc-install-dir=${install_dirs[0]%/}" > "${bin_dir}/${driver}.cfg"
done
