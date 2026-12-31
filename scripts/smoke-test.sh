#!/bin/bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

# Fails the image build if the compiler or the tools don't work, so that a
# broken image is never published.

set -euxo pipefail

dir=$(mktemp -d)
cat > "${dir}/test.cpp" <<"EOF"
#include <chrono>
#include <condition_variable>
#include <iostream>
#include <mutex>
#include <stdexcept>
#include <string>
#include <thread>

int main() {
    // Timed waits fail to link if the compiler's headers don't match glibc.
    std::timed_mutex            timed_mutex;
    std::unique_lock            lock(timed_mutex, std::chrono::milliseconds(1));
    std::condition_variable_any condition;
    condition.wait_for(lock, std::chrono::milliseconds(1));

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
