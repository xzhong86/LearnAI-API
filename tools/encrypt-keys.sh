#!/bin/sh

BIN=$(dirname $(realpath $0))
RSC=./resources

$BIN/key-cipher.rb -e $RSC/keys-raw.txt -i > $RSC/encrypted-keys.txt
