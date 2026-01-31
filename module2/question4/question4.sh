#!/bin/bash

PID=$(ps aux --sort=-%mem | awk 'NR==2{print $2}')
echo "Killing the process with the highest memory usage: PID = $PID"
sudo kill -9 "$PID"
