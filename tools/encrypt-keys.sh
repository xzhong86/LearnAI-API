#!/bin/sh

BIN=$(dirname $(realpath $0))

$BIN/key-cipher.rb -e keys-raw.txt -i > encrypted-keys.txt
