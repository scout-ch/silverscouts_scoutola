#!/bin/bash
envsubst < config.php > config.php
exec "$@"
