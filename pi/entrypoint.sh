#!/bin/bash
export PATH="/home/ubuntu/.local/bin:/home/ubuntu/.local/sbin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/sbin:/home/linuxbrew/.linuxbrew/bin:/home/linuxbrew/.linuxbrew/sbin"
export NVM_DIR="$HOME/.nvm"
\. "$NVM_DIR/nvm.sh"
exec "$@"
