#!/bin/bash
set -euo pipefail

curl -fsSL https://apt.llvm.org/llvm-snapshot.gpg.key | sudo gpg --dearmor -o /usr/share/keyrings/llvm.gpg
gpg --show-keys --with-colons /usr/share/keyrings/llvm.gpg | grep '^fpr:::::::::6084F3CF814B57C1CF12EFD515CF4D18AF4F7421:'
echo "deb [signed-by=/usr/share/keyrings/llvm.gpg] https://apt.llvm.org/noble/ llvm-toolchain-noble-$1 main" | sudo tee /etc/apt/sources.list.d/llvm.list
sudo apt-get update
sudo apt-get install -y "clang-$1" "llvm-$1"
echo "/usr/lib/llvm-$1/bin" >> "$GITHUB_PATH"
"/usr/lib/llvm-$1/bin/clang" --version
"/usr/lib/llvm-$1/bin/opt" --version
