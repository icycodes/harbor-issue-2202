#!/bin/bash

mkdir -p /app && env > /app/entypoint_env.txt
exec "$@"
