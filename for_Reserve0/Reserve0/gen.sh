#!/bin/bash

localpath=$(cd $(dirname $0) && pwd)

dest=$1
size_m=$2
filelist=($3)
bs=4096

size_b=$(($size_m*1024*1024)) # 16M

dd if=/dev/zero of=$dest bs=$bs count=$((size_b/bs)) 2>/dev/null

$localpath/mformat -i $dest ::

for f in ${filelist[@]}; do
    $localpath/mcopy -i $dest $f  ::
done
