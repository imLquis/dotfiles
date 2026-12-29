#!/bin/bash
# Compile the watcher to wallpaper/bin/wallpaper-watch (ignored by git).
set -e
cd "$(dirname "$0")"
mkdir -p bin
swiftc -O -o bin/wallpaper-watch Watch.swift
# With a certificate, macOS remembers from build to build that it may reach Obsidian's vaults
identity="$(security find-identity -v -p codesigning | awk '/Apple Development|Developer ID/ { print $2; exit }')"
codesign --force --identifier local.wallpaper-watch --sign "${identity:--}" bin/wallpaper-watch
echo "built $(pwd)/bin/wallpaper-watch"
