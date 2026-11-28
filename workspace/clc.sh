#!/bin/bash
exec "$(dirname "$(readlink "$0" || echo "$0")")/agent.sh" claude "$@"
