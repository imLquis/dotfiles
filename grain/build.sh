#!/bin/bash
# Compile the grain overlay to grain/bin/grain (ignored by git).
set -e
cd "$(dirname "$0")"
mkdir -p bin
swiftc -O -o bin/grain Grain.swift
echo "built $(pwd)/bin/grain"
