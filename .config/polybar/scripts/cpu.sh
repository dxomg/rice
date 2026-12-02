#!/bin/bash
# Polybar CPU module: usage + package temp with icon
cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print int($2+$4)}')
cpu_temp=$(sensors | grep "Package id 0" | grep -oP '(?<=\+)[0-9.]+' | head -1)
echo " ${cpu_usage}% ${cpu_temp}°C"
