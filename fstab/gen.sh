#!/bin/bash

src=$1
dst=$2

mkdir -p $(dirname $dst)
cp $src $dst

if [ "$PRODUCT_VIRTUAL_AB" == "false" ]; then
    sed -i 's/,slotselect//g' $dst
    sed -i '/userdata/i \/dev\/block\/by-name\/cache                               \/cache       ext4     noatime,nosuid,nodev,barrier=1,data=ordered,nomblk_io_submit,noauto_da_alloc,errors=panic wait,check,formattable' $dst
    sed -i '/userdata/i \/dev\/block\/by-name\/recovery                            \/recovery    emmc     defaults                     defaults' $dst
fi

if [ "$BOARD_HAS_SECURE_OS" != "true" ]; then
    sed -i 's/,avb=.*$//g' $dst
    if [ "$BOARD_HAS_FILE_ENCRYPT" != "true" ]; then
        sed -i 's/,fileencryption=.*$//g' $dst
    fi
fi
