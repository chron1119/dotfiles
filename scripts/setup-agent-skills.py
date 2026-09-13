from __future__ import annotations

import argparse
import os
import sys
from pathlib import Path


SCRIPT_DIR = Path(__file__).resolve().parent
DOTFILES_ROOT = SCRIPT_DIR.parent

DEFAULT_SOURCE_DIR = DOTFILES_ROOT / "agent-skills"
DEFAULT_TARGET_DIR = Path.home() / ".agents" / "skills"


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Create symlinks for user-defined Agent Skills."
    )
    parser.add_argument(
        "--source",
        type=Path,
        default=DEFAULT_SOURCE_DIR,
        help=f"Skill source directory (default: {DEFAULT_SOURCE_DIR})",
    )
    parser.add_argument(
        "--target",
        type=Path,
        default=DEFAULT_TARGET_DIR,
        help=f"Skill target directory (default: {DEFAULT_TARGET_DIR})",
    )
    parser.add_argument(
        "--force",
        action="store_true",
        help="Replace conflicting symbolic links.",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Show what would be done without making changes.",
    )

    return parser.parse_args()


def find_skills(source_dir: Path) -> list[Path]:
    skills: list[Path] = []

    for path in sorted(source_dir.iterdir()):
        if not path.is_dir():
            continue

        skill_file = path / "SKILL.md"

        if not skill_file.is_file():
            print(f"[skip] {path.name}: SKILL.md not found")
            continue

        skills.append(path)

    return skills


def same_link(link: Path, target: Path) -> bool:
    if not link.is_symlink():
        return False

    try:
        return link.resolve(strict=False) == target.resolve(strict=False)
    except OSError:
        return False


def create_symlink(
    source: Path,
    destination: Path,
    *,
    force: bool,
    dry_run: bool,
) -> bool:
    if destination.is_symlink():
        if same_link(destination, source):
            print(f"[ok]   {destination.name}")
            return True

        current_target = destination.resolve(strict=False)

        if not force:
            print(
                f"[error] {destination} already points to "
                f"{current_target}"
            )
            return False

        print(
            f"[replace] {destination}: "
            f"{current_target} -> {source}"
        )

        if not dry_run:
            destination.unlink()

    elif destination.exists():
        print(
            f"[error] {destination} already exists and is not a symlink. "
            "It will not be removed automatically."
        )
        return False

    else:
        print(f"[link]  {destination} -> {source}")

    if dry_run:
        return True

    try:
        destination.symlink_to(
            source.resolve(),
            target_is_directory=True,
        )
    except OSError as exc:
        if os.name == "nt" and getattr(exc, "winerror", None) == 1314:
            print(
                "[error] Windows denied symbolic link creation.\n"
                "        Enable Windows Developer Mode or run the shell "
                "with sufficient privileges."
            )
        else:
            print(f"[error] Failed to create symlink: {exc}")

        return False

    return True


def main() -> int:
    args = parse_args()

    source_dir = args.source.expanduser().resolve()
    target_dir = args.target.expanduser()

    if not source_dir.is_dir():
        print(f"[error] Source directory does not exist: {source_dir}")
        return 1

    skills = find_skills(source_dir)

    if not skills:
        print(f"[warn] No Agent Skills found in {source_dir}")
        return 0

    if target_dir.exists() and not target_dir.is_dir():
        print(f"[error] Target is not a directory: {target_dir}")
        return 1

    if not target_dir.exists():
        print(f"[mkdir] {target_dir}")

        if not args.dry_run:
            target_dir.mkdir(parents=True)

    success = True

    for skill in skills:
        destination = target_dir / skill.name

        if not create_symlink(
            skill,
            destination,
            force=args.force,
            dry_run=args.dry_run,
        ):
            success = False

    return 0 if success else 1


if __name__ == "__main__":
    sys.exit(main())