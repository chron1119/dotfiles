from __future__ import annotations

import argparse
import os
import shutil
import subprocess
import sys
from pathlib import Path


SCRIPT_DIR = Path(__file__).resolve().parent
DOTFILES_ROOT = SCRIPT_DIR.parent

# 確認対象のディレクトリ。selene はこのディレクトリで実行し、各自の selene.toml を使う。
LUA_DIRS = ("nvim", "wezterm")
# stylua の設定があるディレクトリだけ整形を確認する。
STYLUA_CONFIGS = {"nvim": DOTFILES_ROOT / "nvim" / "stylua.toml"}

OK = "OK"
FAIL = "FAIL"
SKIPPED = "SKIPPED"

# 構文確認だけを行う。プラグインは読み込まない。
SYNTAX_CHECK_LUA = """
local failed = 0
for path in (os.getenv("CHECK_LUA_FILES") or ""):gmatch("[^\\n]+") do
  local ok, err = loadfile(path)
  if not ok then
    io.stderr:write(err .. "\\n")
    failed = failed + 1
  end
end
os.exit(failed == 0 and 0 or 1)
"""


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description=(
            "Check syntax, formatting (stylua) and lint (selene) of Lua files "
            "under nvim/ and wezterm/."
        )
    )
    parser.add_argument(
        "paths",
        nargs="*",
        type=Path,
        help="Lua files to check (default: uncommitted changes).",
    )
    parser.add_argument(
        "--base",
        help="Check files changed between this revision and HEAD.",
    )
    parser.add_argument(
        "--strict",
        action="store_true",
        help="Treat skipped checks (tool not found) as failures.",
    )
    return parser.parse_args()


def git_lines(*args: str) -> list[str]:
    result = subprocess.run(
        ["git", *args],
        cwd=DOTFILES_ROOT,
        capture_output=True,
        text=True,
        check=True,
    )
    return [line for line in result.stdout.splitlines() if line]


def is_target(rel: Path) -> bool:
    return rel.suffix == ".lua" and len(rel.parts) > 1 and rel.parts[0] in LUA_DIRS


def collect_targets(args: argparse.Namespace) -> list[Path]:
    """リポジトリのルートからの相対パスで、存在する対象ファイルを返す。"""
    if args.paths:
        targets = []
        for path in args.paths:
            resolved = path.resolve()
            try:
                rel = resolved.relative_to(DOTFILES_ROOT)
            except ValueError:
                print(f"error: outside of dotfiles: {path}", file=sys.stderr)
                sys.exit(2)
            if not is_target(rel):
                print(f"error: not a Lua file under {'/'.join(LUA_DIRS)}: {path}", file=sys.stderr)
                sys.exit(2)
            if not resolved.is_file():
                print(f"error: file not found: {path}", file=sys.stderr)
                sys.exit(2)
            targets.append(rel)
        return sorted(set(targets))

    if args.base:
        names = git_lines("diff", "--name-only", args.base, "HEAD")
    else:
        names = git_lines("diff", "--name-only", "HEAD")
        names += git_lines("ls-files", "--others", "--exclude-standard")

    targets = {Path(name) for name in names}
    return sorted(rel for rel in targets if is_target(rel) and (DOTFILES_ROOT / rel).is_file())


def mason_bin_dir() -> Path:
    if os.name == "nt":
        base = Path(os.environ.get("LOCALAPPDATA", Path.home() / "AppData" / "Local"))
        return base / "nvim-data" / "mason" / "bin"
    base = Path(os.environ.get("XDG_DATA_HOME", Path.home() / ".local" / "share"))
    return base / "nvim" / "mason" / "bin"


def find_tool(name: str) -> str | None:
    """PATH を優先し、なければ Mason の bin から探す。"""
    return shutil.which(name) or shutil.which(name, path=str(mason_bin_dir()))


def run(cmd: list[str], cwd: Path, env: dict[str, str] | None = None) -> bool:
    print(f"$ {' '.join(cmd)}  (in {cwd.relative_to(DOTFILES_ROOT) if cwd != DOTFILES_ROOT else '.'})")
    result = subprocess.run(cmd, cwd=cwd, env=env)
    return result.returncode == 0


def check_syntax(targets: list[Path]) -> str:
    nvim = shutil.which("nvim")
    if not nvim:
        print("nvim not found")
        return SKIPPED
    env = dict(os.environ)
    env["CHECK_LUA_FILES"] = "\n".join(str(DOTFILES_ROOT / rel) for rel in targets)
    cmd = [nvim, "--clean", "--headless", "-c", f"lua {SYNTAX_CHECK_LUA}"]
    print(f"$ nvim --clean --headless (loadfile {len(targets)} files)")
    result = subprocess.run(cmd, cwd=DOTFILES_ROOT, env=env)
    return OK if result.returncode == 0 else FAIL


def check_stylua(targets: list[Path]) -> str:
    groups = {
        d: [rel for rel in targets if rel.parts[0] == d] for d in STYLUA_CONFIGS
    }
    groups = {d: files for d, files in groups.items() if files}
    if not groups:
        print("no files with stylua config")
        return OK
    stylua = find_tool("stylua")
    if not stylua:
        print("stylua not found (PATH / Mason)")
        return SKIPPED
    ok = True
    for d, files in groups.items():
        cmd = [stylua, "--check", "--config-path", str(STYLUA_CONFIGS[d].relative_to(DOTFILES_ROOT))]
        ok = run(cmd + [str(f) for f in files], DOTFILES_ROOT) and ok
    return OK if ok else FAIL


def check_selene(targets: list[Path]) -> str:
    selene = find_tool("selene")
    if not selene:
        print("selene not found (PATH / Mason)")
        return SKIPPED
    ok = True
    for d in LUA_DIRS:
        files = [str(Path(*rel.parts[1:])) for rel in targets if rel.parts[0] == d]
        if files:
            ok = run([selene, *files], DOTFILES_ROOT / d) and ok
    return OK if ok else FAIL


def main() -> int:
    # 外部コマンドの出力と順序が入れ替わらないよう、行ごとに出力する
    sys.stdout.reconfigure(line_buffering=True)
    args = parse_args()
    if args.paths and args.base:
        print("error: paths and --base cannot be used together", file=sys.stderr)
        return 2

    try:
        targets = collect_targets(args)
    except subprocess.CalledProcessError as e:
        print(f"error: git failed: {e.stderr.strip()}", file=sys.stderr)
        return 2

    if not targets:
        print("No Lua files to check.")
        return 0

    print("Targets:")
    for rel in targets:
        print(f"  {rel}")

    results = {}
    for name, check in (("syntax", check_syntax), ("stylua", check_stylua), ("selene", check_selene)):
        print(f"\n== {name} ==")
        results[name] = check(targets)

    print("\n== summary ==")
    for name, status in results.items():
        print(f"  {name}: {status}")

    if FAIL in results.values():
        return 1
    if args.strict and SKIPPED in results.values():
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
