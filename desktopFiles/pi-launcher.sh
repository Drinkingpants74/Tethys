#!/bin/sh

# Set node paths
\. $HOME/.config/nvm/nvm.sh

foot --hold -e bash -c 'NODE_OPTIONS=--use-system-ca /home/steve/.pi/agent/bin/pi'
