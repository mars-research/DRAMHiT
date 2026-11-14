#!/usr/bin/env bash
# Fetch the task-2 compilers from the nixpkgs flake registry and link them as compilers/<name>/bin/{cc,c++}.
set -euo pipefail
cd "$(dirname "$0")"
NIX="nix --extra-experimental-features nix-command --extra-experimental-features flakes"
for spec in gcc15:gcc15:gcc:g++ gcc14:gcc14:gcc:g++ clang21:clang_21:clang:clang++; do
  IFS=: read n attr c x <<<"$spec"
  s=$($NIX build --no-link --print-out-paths "nixpkgs#$attr" | grep -v -- '-man$' | head -1)
  mkdir -p "$n/bin"; ln -sf "$s/bin/$c" "$n/bin/cc"; ln -sf "$s/bin/$x" "$n/bin/c++"
  echo "$n -> $s ($("$n/bin/c++" --version | head -1))"
done
