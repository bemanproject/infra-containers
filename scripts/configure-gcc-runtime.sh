#!/bin/bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

# Makes the runtime libraries of a GCC installation visible to the dynamic
# loader. Ubuntu's own programs need a libstdc++.so.6 at least as new as
# Ubuntu's, so the given directory only gets priority if its copy is newer.
# Usage: configure-gcc-runtime.sh <lib directory>

set -euxo pipefail

lib_dir=$1
ours=$(basename "$(readlink -f "${lib_dir}/libstdc++.so.6")")
system=$(basename "$(readlink -f "/usr/lib/$(uname -m)-linux-gnu/libstdc++.so.6")")

# ldconfig reads these files in alphabetical order, and the first match wins.
if [[ $(printf '%s\n' "${system}" "${ours}" | sort -V | tail -1) == "${ours}" ]]; then
    priority=00
else
    priority=zz
fi
echo "${lib_dir}" > "/etc/ld.so.conf.d/${priority}-gcc.conf"
ldconfig
