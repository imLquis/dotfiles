#!/bin/bash
# Compile the wallpaper veil to veil/bin/veil (ignored by git).
set -e
cd "$(dirname "$0")"
mkdir -p bin
swiftc -O -o bin/veil Veil.swift
echo "built $(pwd)/bin/veil"
