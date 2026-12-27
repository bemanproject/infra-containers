#!/bin/bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

# Fails the image build if the compiler or the tools don't work, so that a
# broken image is never published.

set -euxo pipefail

dir=$(mktemp -d)
cat > "${dir}/test.cpp" <<"EOF"
#include <iostream>
#include <stdexcept>
#include <string>
#include <thread>

int main() {
    std::string message;
    std::thread([&] { message = "compiler works"; }).join();
    try {
        throw std::runtime_error(message);
    } catch (const std::exception& e) {
        std::cout << e.what() << std::endl;
    }
}
EOF

stdlib_flags=("")
if [[ $(c++ --version) == *clang* ]]; then
    stdlib_flags=(-stdlib=libstdc++ -stdlib=libc++)
fi
for flag in "${stdlib_flags[@]}"; do
    c++ -std=c++20 ${flag:+"${flag}"} -pthread "${dir}/test.cpp" -o "${dir}/test"
    [[ $("${dir}/test") == "compiler works" ]]
done
rm -r "${dir}"

cmake --version
ninja --version
git --version
gcovr --version
jq --version
vcpkg version
