#!/bin/bash

mkdir -p dir1
touch dir1/m1q5test1.txt dir1/m1q5test2.txt dir1/m1q5test3.txt

ls -lt dir1 > dir1/time_sorted_file.txt

cat dir1/time_sorted_file.txt
