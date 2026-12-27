# Beman Container Infrastructure

<!--
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-->

This repository contains the infrastructure for the Beman project's Docker images. See the
organization's [GitHub Packages page](https://github.com/orgs/bemanproject/packages) for
more information.

## Images

This project builds the following images intended for use by CI for Beman libraries:

- `ghcr.io/bemanproject/infra-containers-gcc`
  - `trunk` (rebuilt weekly)
  - `latest`/`16`/`16.2.0`
  - `15`/`15.3.0`
  - `14`/`14.4.0`
  - `13`/`13.5.0`
  - `12`/`12.5.0`
  - `11`/`11.5.0`
- `ghcr.io/bemanproject/infra-containers-clang`
  - `trunk` (rebuilt weekly)
  - `latest`/`23` (rebuilt weekly from the release branch)
  - `22`/`22.1.8`
  - `21`/`21.1.8`
  - `20`/`20.1.8`
  - `19`/`19.1.7`
  - `18`/`18.1.8`
  - `17`/`17.0.6`

Along with the compiler version specified in the tag, these images contain CMake 4.4.3,
vcpkg (at `VCPKG_ROOT`), and recent versions of ninja, git, gcovr, and jq.

## Choosing a libstdc++ Version for Clang

The Clang images contain libc++ and the libstdc++ versions of GCC 11 to 16. The default is
libstdc++ 16, except for Clang 18 (14) and Clang 17 (13), which can't compile newer versions
in every language mode. To use a different version, pass its directory to Clang with
`--gcc-install-dir`, for example:

```bash
cmake -B build -S . -DCMAKE_CXX_COMPILER=clang++ \
  -DCMAKE_CXX_FLAGS="--gcc-install-dir=$(echo /opt/gcc/14/lib/gcc/*/*)"
```

This selects the headers and the files used for linking. At run time, programs always load
the newest libstdc++, which is backwards compatible.

## Known Issues

Programs built with Clang 17's ThreadSanitizer crash at startup on systems with a high
`vm.mmap_rnd_bits` setting. Run them with `setarch -R` to avoid this.

## Implementation Details

The images are based on Ubuntu 26.04 and take each component from a source that publishes new
versions quickly and keeps old ones available:

- Clang 17 to 21 come from Ubuntu. Newer versions and trunk come from
  [apt.llvm.org](https://apt.llvm.org), which packages snapshots of LLVM's branches.
- GCC releases, and the libstdc++ versions in the Clang images, come from the
  [Docker official images](https://hub.docker.com/_/gcc).
- GCC trunk is built from source, by `Dockerfile.fromsource`. To build a fork instead, set
  its `gcc_repository` and `gcc_ref` build arguments.
- CMake comes from Kitware's release binaries.

To build an image locally:

```bash
docker build -f Dockerfile.test --target gcc --build-arg compiler_version=16.2.0 .
docker build -f Dockerfile.test --target clang --build-arg compiler_version=17 \
  --build-arg libstdcxx_version=13 .
```

## Adding Packages

If these images are missing a tool that you need, either:

- Submit a pull request adding the Ubuntu package for that tool to `scripts/install-tools.sh`
  (preferred), or:
- Install the tool inline in the CI job with `apt-get update` and
  `apt-get install -y <your-package-name>`.
