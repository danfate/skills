#!/usr/bin/env bash
set -euo pipefail

ZOCR_BASE_URL="${ZOCR_BASE_URL:-http://localhost:5080}"
ZOCR_TOKEN="${ZOCR_TOKEN:-}"
MAX_FILE_SIZE="${ZOCR_MAX_FILE_SIZE:-10485760}"

AUTH_HEADER=()
if [[ -n "$ZOCR_TOKEN" ]]; then
    AUTH_HEADER=("-H" "Authorization: Bearer ${ZOCR_TOKEN}")
fi

usage() {
    cat <<'EOF'
Usage: zocr.sh <command> [args]

Commands:
  health                 Check zocr service health
  upload <file_path>     OCR a local image file
  url <image_url>        OCR an image from URL

Environment:
  ZOCR_BASE_URL          Service base URL (default: http://localhost:5080)
  ZOCR_TOKEN             Bearer token if authentication is enabled
  ZOCR_MAX_FILE_SIZE     Max file size in bytes (default: 10485760 = 10MB)
EOF
}

log_error() {
    echo "[zocr error] $*" >&2
}

cmd_health() {
    curl -fsSL "${AUTH_HEADER[@]}" "${ZOCR_BASE_URL%/}/api/health"
}

cmd_upload() {
    local file_path="$1"

    if [[ ! -f "$file_path" ]]; then
        log_error "File not found: $file_path"
        return 1
    fi

    local file_size
    file_size=$(stat -f%z "$file_path" 2>/dev/null || stat -c%s "$file_path" 2>/dev/null)

    if [[ "$file_size" -gt "$MAX_FILE_SIZE" ]]; then
        log_error "File size $file_size exceeds limit $MAX_FILE_SIZE"
        return 1
    fi

    curl -fsSL "${AUTH_HEADER[@]}" \
        -F "file=@${file_path}" \
        "${ZOCR_BASE_URL%/}/api/ocr/upload"
}

cmd_url() {
    local image_url="$1"

    if [[ ! "$image_url" =~ ^https?:// ]]; then
        log_error "Invalid URL (must start with http:// or https://): $image_url"
        return 1
    fi

    curl -fsSL "${AUTH_HEADER[@]}" \
        -G --data-urlencode "url=${image_url}" \
        "${ZOCR_BASE_URL%/}/api/ocr/fetch"
}

main() {
    if [[ $# -lt 1 ]]; then
        usage
        return 1
    fi

    local command="$1"
    shift

    case "$command" in
        health)
            cmd_health "$@"
            ;;
        upload)
            if [[ $# -lt 1 ]]; then
                usage
                return 1
            fi
            cmd_upload "$@"
            ;;
        url)
            if [[ $# -lt 1 ]]; then
                usage
                return 1
            fi
            cmd_url "$@"
            ;;
        -h|--help|help)
            usage
            ;;
        *)
            log_error "Unknown command: $command"
            usage
            return 1
            ;;
    esac
}

main "$@"
