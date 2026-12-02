#!/bin/bash
# Polybar GPU module: utilization + temp with icon
gpu_usage=$(nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader 2>/dev/null | tr -d " %")
gpu_temp=$(nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader 2>/dev/null | tr -d " ")
echo "󰢮 ${gpu_usage}% ${gpu_temp}°C"
