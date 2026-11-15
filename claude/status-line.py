#!/usr/bin/env python3
"""Claude Code の statusLine から呼び出すスクリプト。

標準入力で受け取った JSON を読み取り、1 行のステータスを出力する。
標準ライブラリだけを使い、Linux・macOS・Windows で同じ処理を行う。
"""

from __future__ import annotations

import json
import math
import re
import sys
from datetime import datetime
from typing import Any, Optional


def get(data: Any, *keys: str) -> Any:
    """入れ子の辞書から値を取り出す。途中で見つからなければ None を返す。"""
    for key in keys:
        if not isinstance(data, dict):
            return None
        data = data.get(key)
    return data


def to_number(value: Any) -> Optional[float]:
    """数値（または数値の文字列）を float にする。真偽値・無限大・NaN は None とする。"""
    if isinstance(value, bool):
        return None
    if isinstance(value, (int, float)):
        number = float(value)
    elif isinstance(value, str):
        try:
            number = float(value)
        except ValueError:
            return None
    else:
        return None
    return number if math.isfinite(number) else None


def format_percent(value: float) -> str:
    """整数なら小数点なし、それ以外はそのままの精度で表示する（12.0 → 12、40.5 → 40.5）。"""
    return f"{value:g}"


def format_epoch(value: Any) -> Optional[str]:
    """UNIX 時刻をローカル時刻の "YYYY-MM-DD HH:MM" に変換する。"""
    ts = to_number(value)
    if ts is None:
        return None
    try:
        return datetime.fromtimestamp(int(ts)).strftime("%Y-%m-%d %H:%M")
    except (OverflowError, OSError, ValueError):
        return None


def rate_limit(data: Any, label: str, key: str) -> Optional[str]:
    """使用率とリセット時刻を "5h 12% used/reset 2026-01-01 12:00" の形式にする。"""
    used = to_number(get(data, "rate_limits", key, "used_percentage"))
    if used is None:
        return None
    text = f"{label} {format_percent(used)}% used"
    reset_at = format_epoch(get(data, "rate_limits", key, "resets_at"))
    if reset_at:
        text += f"/reset {reset_at}"
    return text


def basename(path: Any) -> str:
    """末尾のディレクトリ名を返す。Windows の区切り文字（\\）にも対応する。"""
    if not isinstance(path, str):
        return ""
    parts = [part for part in re.split(r"[\\/]", path) if part]
    return parts[-1] if parts else ""


def build_status(data: Any) -> str:
    model = get(data, "model", "display_name")
    effort = get(data, "effort", "level")
    head = str(model) if model else "?"
    if effort:
        head += f":{effort}"

    pct = to_number(get(data, "context_window", "used_percentage"))
    context = int(pct) if pct is not None else 0

    status = f"[{head}] 📁 {basename(get(data, 'workspace', 'current_dir'))} | {context}% context"

    limits = [
        part
        for part in (
            rate_limit(data, "5h", "five_hour"),
            rate_limit(data, "7d", "seven_day"),
        )
        if part
    ]
    if limits:
        status += " | " + ", ".join(limits)
    return status


def main() -> int:
    # Windows では標準入出力の既定の文字コードが UTF-8 とは限らないため、バイト列で扱う。
    raw = sys.stdin.buffer.read().decode("utf-8", errors="replace")
    try:
        data = json.loads(raw) if raw.strip() else {}
    except ValueError:
        data = {}

    sys.stdout.buffer.write((build_status(data) + "\n").encode("utf-8"))
    sys.stdout.flush()
    return 0


if __name__ == "__main__":
    sys.exit(main())
