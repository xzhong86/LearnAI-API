#!/bin/sh

BIN=$(dirname $(realpath $0))

$BIN/key-cipher.rb -d encrypted-keys.txt -i > keys-raw.txt
