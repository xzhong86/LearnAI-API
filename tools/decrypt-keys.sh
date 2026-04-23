#!/bin/sh

BIN=$(dirname $(realpath $0))
RSC=./resources

$BIN/key-cipher.rb -d $RSC/encrypted-keys.txt -i > $RSC/keys-raw.txt
