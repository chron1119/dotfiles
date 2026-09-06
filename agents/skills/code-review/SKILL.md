---
name: code-review
description: Review source code changes, pull requests, commits, diffs, or uncommitted work for correctness bugs, behavioral regressions, security risks, maintainability issues, and missing tests. Use when Codex is asked to review code, inspect a PR, check a branch before merge, audit a patch, compare code against requirements, or give code-review findings without directly editing files.
---

# Code Review

## Core Workflow

1. Identify the review target: uncommitted diff, staged diff, branch versus base, commit range, pull request, or specific files.
2. Read the nearest project instructions first. Then inspect the changed code, related tests, contracts, docs, and call sites needed to judge behavior.
3. Treat the review as a risk-finding pass. Do not edit files unless the user explicitly asks for fixes.
4. Prioritize concrete defects: correctness bugs, regressions, data loss, security/privacy risks, broken API contracts, missing migrations, race conditions, and meaningful test gaps.
5. Distinguish issues introduced by the reviewed changes from pre-existing problems. Mention existing issues only when they affect the reviewed change or validation result.
6. Run or suggest focused checks when they materially improve confidence. Avoid broad or expensive commands unless the change risk justifies them.
7. Report findings first, ordered by severity, with tight file/line references and the impact. If no findings are found, say that clearly and name any unverified risk.

## Evidence Gathering

- Use `git status`, `git diff`, `git diff --staged`, `git log`, and `git show` according to the requested review target.
- Inspect tests that should cover the changed behavior before concluding a test gap exists.
- Follow data and control flow far enough to confirm whether the issue can happen at runtime.
- Prefer primary project evidence over speculation: code paths, schemas, generated types, fixtures, migrations, docs, and CI scripts.
- When reviewing UI changes, check responsive states, loading/error/empty states, accessibility basics, and test selectors when relevant.
- When reviewing backend changes, check API contracts, validation, persistence boundaries, transactions, migrations, error handling, and dependency injection.
- Read `references/review-checklists.md` when the diff spans multiple layers or when a broader checklist would reduce blind spots.

## Output Shape

Use this order by default:

1. Findings: severity, location, issue, impact, and suggested correction.
2. Open questions or assumptions: only decisions needed from the user or facts that could not be verified.
3. Tests or checks run: include important failures and distinguish reviewed-change failures from existing failures.
4. Summary: brief overall judgment.

Use severity labels sparingly:

- Blocker: Must fix before merge because the change is unsafe or breaks a critical workflow.
- Critical: High-impact correctness, security, data, migration, or contract issue.
- Major: Likely regression, missing required validation, or significant test gap.
- Minor: Maintainability, clarity, or low-risk edge case worth addressing.

## Review Style

- Be direct and specific. Avoid rewriting the whole patch unless asked.
- Prefer small, actionable findings over broad advice.
- Include code references for local files whenever possible.
- Explain Python issues with concrete examples when the user may benefit from beginner-friendly context.
- Keep optional improvements separate from defects so the merge decision stays clear.
- If evidence is incomplete, state what was inspected and what remains unverified.

## Human-Led Development Context

Apply these additional checks only when the user or project adopts human-led, AI-assisted development. Preserve ordinary review behavior elsewhere.

- Read the applicable Spec, acceptance criteria, and TDD exceptions when available. Check expected values against requirements or domain examples, not only the implementation.
- Check observable behavior and meaningful regression coverage. For TDD exceptions, report missing alternative verification when material; an approved exception alone is not a defect.
- Do not infer that Red → Green → Refactor occurred from the final code or passing tests. Use recorded or observed evidence; otherwise mark process history unverified without demanding every cycle log.
- Separate correctness findings from optional learning questions. Do not infer the implementer's understanding from code quality or provide unsolicited complete rewrites in a learning-oriented review.
- Code review does not replace human acceptance or understanding confirmation. Do not edit implementation unless requested.
