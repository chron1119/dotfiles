#!/usr/bin/env bash
# Claude Code の statusLine から呼び出すスクリプト。
# 標準入力で受け取った JSON を jq で読み取り、1 行のステータスを出力する。

# jq がなければ何も出力せずに終了し、ステータスラインを表示しない（未設定時と同じ状態にする）。
if ! command -v jq >/dev/null 2>&1; then
    while IFS= read -r _; do :; done
    exit 0
fi

input=$(cat)

field() {
    printf '%s' "$input" | jq -r "$1 // empty" 2>/dev/null
}

# UNIX 時刻を "YYYY-MM-DD HH:MM" に変換する。GNU date (Linux) と BSD date (macOS) の両方に対応。
format_epoch() {
    local ts=${1%%.*}
    case "$ts" in
    '' | *[!0-9]*) return 1 ;;
    esac
    date -d "@$ts" '+%Y-%m-%d %H:%M' 2>/dev/null || date -r "$ts" '+%Y-%m-%d %H:%M' 2>/dev/null
}

# 使用率とリセット時刻を "5h 12% used/reset 2026-01-01 12:00" の形式にする。値がなければ何も出力しない。
rate_limit() {
    local label=$1 key=$2 used resets reset_at
    used=$(field ".rate_limits.$key.used_percentage")
    [ -n "$used" ] || return 0
    resets=$(field ".rate_limits.$key.resets_at")
    if reset_at=$(format_epoch "$resets"); then
        printf '%s %s%% used/reset %s' "$label" "$used" "$reset_at"
    else
        printf '%s %s%% used' "$label" "$used"
    fi
}

MODEL=$(field '.model.display_name')
EFFORT=$(field '.effort.level')
DIR=$(field '.workspace.current_dir')
PCT=$(field '.context_window.used_percentage')
PCT=${PCT:-0}
PCT=${PCT%%.*}

status="[${MODEL:-?}${EFFORT:+:$EFFORT}] 📁 ${DIR##*/} | ${PCT}% context"

limits=""
for spec in "5h five_hour" "7d seven_day"; do
    part=$(rate_limit ${spec})
    [ -n "$part" ] && limits="${limits:+$limits, }$part"
done
[ -n "$limits" ] && status="$status | $limits"

printf '%s\n' "$status"
