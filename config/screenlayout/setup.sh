#! /bin/bash
xrandr --output Virtual-1 --auto --primary \
	--output Virtual-2 --auto --right-of Virtual-1

nohup get-volume.sh 2>&1 &
nohup get-brightness.sh 2>&1 &
nohup bitcoin_bpi.sh 2>&1 &

nohup systemctl --user start dunst
nohup xmobar -x 1 .xmobarrc2 2>&1 &
