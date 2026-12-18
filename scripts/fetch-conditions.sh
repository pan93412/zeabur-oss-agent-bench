#!/usr/bin/env bash
# Puts each condition's CLIs in conditions/<C>/bin and checks them against its manifest.json.
#
#   scripts/fetch-conditions.sh A        download the release assets
#   scripts/fetch-conditions.sh B <src>  build from the pinned commits; <src> holds clones of
#                                        zeabur, identity and zeatend (needs Nix, Linux arm64)
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
condition=${1:?condition A or B}
manifest="$root/conditions/$condition/manifest.json"
bin="$root/conditions/$condition/bin"
mkdir -p "$bin"

check() {
  local name=$1 file=$2 field=$3
  local want got
  want=$(jq -r ".binaries[\"$name\"].$field" "$manifest")
  got=$(sha256sum "$file" | cut -d' ' -f1)
  [[ "$want" == "$got" ]] || { echo "$name: sha256 $got, manifest says $want" >&2; exit 1; }
}

case $condition in
A)
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  for name in zeaburctl zeabur-identityctl zeatend; do
    curl -fsSL -o "$tmp/$name.tar.gz" "$(jq -r ".binaries[\"$name\"].asset" "$manifest")"
    check "$name" "$tmp/$name.tar.gz" sha256
    tar -xzf "$tmp/$name.tar.gz" -C "$tmp" "$name"
    install -m 0755 "$tmp/$name" "$bin/$name"
    check "$name" "$bin/$name" sha256_binary
  done
  ;;
B)
  src=${2:?directory with clones of zeabur, identity and zeatend}
  build() {
    local repo=$1 commit=$2 command=$3
    git -C "$src/$repo" fetch --quiet origin "$commit"
    git -C "$src/$repo" checkout --quiet --detach "$commit"
    (cd "$src/$repo" && nix develop -c bash -c "$command")
  }
  target=aarch64-unknown-linux-musl
  build zeatend "$(jq -r '.binaries.zeatend.commit' "$manifest")" \
    "cargo build --release --locked -p zeatend --target $target"
  install -m 0755 "$src/zeatend/target/$target/release/zeatend" "$bin/zeatend"
  build identity "$(jq -r '.binaries["zeabur-identityctl"].commit' "$manifest")" \
    "cargo build --release --locked -p zeabur-identityctl --target $target"
  install -m 0755 "$src/identity/target/$target/release/zeabur-identityctl" "$bin/zeabur-identityctl"
  build zeabur "$(jq -r '.binaries.zeaburctl.commit' "$manifest")" \
    "scripts/release-build-zeaburctl.sh compile v0.3.13 linux arm64 $src/zeaburctl-dist"
  install -m 0755 "$src/zeabur/target/$target/release/zeaburctl" "$bin/zeaburctl"
  # A Rust build is not bit-for-bit reproducible across machines; report the hashes.
  sha256sum "$bin"/*
  ;;
*)
  echo "unknown condition $condition" >&2
  exit 1
  ;;
esac
