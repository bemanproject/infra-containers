#!/bin/bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

# Runs a command that needs the network, retrying for about five minutes, so
# that a short outage doesn't fail an image build.
# Usage: retry.sh <command> [<argument>...]

for delay in 5 10 20 40 60 60 60 60; do
    "$@" && exit
    echo "retry.sh: '$*' failed, trying again in ${delay} seconds" >&2
    sleep "${delay}"
done
exec "$@"
