#!/bin/bash
set -euo pipefail

export DB_NAME="${DB_NAME:-osclass}"
export DB_USER="${DB_USER:-osclass}"
export DB_PASSWORD="${DB_PASSWORD:-osclass}"
export DB_HOST="${DB_HOST:-db}"
export DB_TABLE_PREFIX="${DB_TABLE_PREFIX:-oc_}"
export REL_WEB_URL="${REL_WEB_URL:-/}"
export WEB_PATH="${WEB_PATH:-http://localhost:8000/}"

export OSC_DEBUG="${OSC_DEBUG:-false}"
export OSC_DEBUG_DB="${OSC_DEBUG_DB:-false}"
export OSC_DEBUG_LOG="${OSC_DEBUG_LOG:-false}"
export OSC_DEBUG_DB_LOG="${OSC_DEBUG_DB_LOG:-false}"
export OSC_DEBUG_DB_EXPLAIN="${OSC_DEBUG_DB_EXPLAIN:-false}"
export OSC_DEBUG_CACHE="${OSC_DEBUG_CACHE:-false}"
export OSC_DEBUG_DB_AJAX_PRINT="${OSC_DEBUG_DB_AJAX_PRINT:-false}"
export OSC_DEBUG_TRANSLATIONS="${OSC_DEBUG_TRANSLATIONS:-false}"

envsubst < .docker/config.php > config.php
exec "$@"
