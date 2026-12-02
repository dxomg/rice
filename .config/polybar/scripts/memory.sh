#!/bin/bash
# Polybar memory module: used/total with icon
free -h | awk '/Mem:/ {print " " $3 "/" $2}'
