#!/usr/bin/env bash
docker build -t pi pi
docker run --rm -it --add-host=host.docker.internal:host-gateway pi
