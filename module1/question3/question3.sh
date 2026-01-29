#!/bin/bash

mkdir -p dir1/dir2
touch dir1/dir2/m1q3test.txt
ln -s dir1/dir2/m1q3test.txt dir1/m1q3test_softlink.txt

ls -l dir1
