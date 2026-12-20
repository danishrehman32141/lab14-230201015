#!/usr/bin/env bash
# The "by hand" way: a list of steps. Run it twice and watch what happens.
set -e
P=lab14x
docker network create "$P-net"
docker run -d --name "$P-web-0" --network "$P-net" nginx:1.27-alpine
docker run -d --name "$P-web-1" --network "$P-net" nginx:1.27-alpine
echo "done"
