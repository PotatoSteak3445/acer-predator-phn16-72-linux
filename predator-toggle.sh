#!/bin/bash

gaming() {
    echo "Switching to Gaming Mode..."
    sudo rm -f /etc/modprobe.d/blacklist-linuwu.conf
    sudo rmmod acer_wmi 2>/dev/null
    sudo modprobe linuwu_sense
    sudo systemctl start damx-daemon.service
    sleep 2
    nohup /usr/local/bin/DAMX > /dev/null 2>&1 &
    echo "Gaming Mode ON 🎮"
}

chill() {
    echo "Switching to Chill Mode..."
    pkill -f DAMX 2>/dev/null
    sudo systemctl stop damx-daemon.service
    sleep 1
    sudo rmmod linuwu_sense 2>/dev/null
    sudo modprobe acer_wmi
    echo "blacklist linuwu_sense" | sudo tee /etc/modprobe.d/blacklist-linuwu.conf > /dev/null


# Reset keyboard to default blue
    sudo rmmod acer_wmi 2>/dev/null
    sudo insmod ~/acer-predator-turbo-and-rgb-keyboard-linux-module/src/facer.ko
    sudo python3 ~/acer-predator-turbo-and-rgb-keyboard-linux-module/facer_rgb.py -m 0 -z 1 -cR 0 -cG 0 -cB 255 -b 100
    sudo python3 ~/acer-predator-turbo-and-rgb-keyboard-linux-module/facer_rgb.py -m 0 -z 2 -cR 0 -cG 0 -cB 255 -b 100
    sudo python3 ~/acer-predator-turbo-and-rgb-keyboard-linux-module/facer_rgb.py -m 0 -z 3 -cR 0 -cG 0 -cB 255 -b 100
    sudo python3 ~/acer-predator-turbo-and-rgb-keyboard-linux-module/facer_rgb.py -m 0 -z 4 -cR 0 -cG 0 -cB 255 -b 100
    sudo rmmod facer 2>/dev/null
    sudo modprobe acer_wmi
    echo "Chill Mode ON 😎"
}

case "$1" in
    gaming) gaming ;;
    chill) chill ;;
    *) echo "Usage: predator gaming | predator chill" ;;
esac
