#!/usr/bin/env bash
set -uo pipefail

# 状態ごとのスタイル
STYLE_RUNNING="fg=#a1d8e6"
STYLE_URGENT="fg=#40e0d0,bold"
STYLE_PAUSED="fg=#839496"
STYLE_FINISHED="fg=#ffffff,bg=#2f7a4f,bold"
STYLE_ERROR="fg=#f0908d,bg=#a61f24,bold"
STYLE_SEPARATOR="fg=#93a1a1"

if ! command -v timer >/dev/null 2>&1; then
    exit 0
fi

RAW_OUTPUT="$(timer status --raw 2>/dev/null)" || exit 0
[[ -n "$RAW_OUTPUT" ]] || exit 0

read -r state value _ <<<"$RAW_OUTPUT"

text=""
style=""

case "$state" in
running)
    [[ "$value" =~ ^[0-9]+$ ]] || exit 0
    sec=$((10#$value))
    if ((sec >= 60)); then
        min=$((sec / 60))
        text="timer: ${min} min"
        style="$STYLE_RUNNING"
    else
        printf -v text 'timer: %02d sec' "$sec"
        style="$STYLE_URGENT"
    fi
    ;;
paused)
    [[ "$value" =~ ^[0-9]+$ ]] || exit 0
    sec=$((10#$value))
    if ((sec >= 60)); then
        min=$((sec / 60))
        text="timer: ${min} min (stop)"
    else
        printf -v text 'timer: %02d sec (stop)' "$sec"
    fi
    style="$STYLE_PAUSED"
    ;;
finished)
    [[ "$value" =~ ^[0-9]+$ ]] || exit 0
    elapsed=$((10#$value))
    if ((elapsed < 60)); then
        text="timer: done"
    elif ((elapsed < 3600)); then
        min=$((elapsed / 60))
        text="timer: done (+${min}min)"
    else
        text="timer: done (+1h over)"
    fi
    style="$STYLE_FINISHED"
    ;;
error)
    [[ -n "${value:-}" ]] || exit 0
    text="timer: err ${value}"
    style="$STYLE_ERROR"
    ;;
*)
    exit 0
    ;;
esac

printf '#[%s] %s #[default]#[%s]│#[default]' "$style" "$text" "$STYLE_SEPARATOR"
