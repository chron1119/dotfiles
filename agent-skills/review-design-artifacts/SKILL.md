---
name: review-design-artifacts
description: Review design documents, feature specifications, ADRs, technical proposals, and implementation plans before coding or documentation updates. Use when Codex is asked to review, sanity-check, critique, compare, or find contradictions, risks, missing decisions, unclear scope, test gaps, rollout concerns, or doc/code consistency issues in plans, specs, ADRs, or design docs.
---

# Review Design Artifacts

## Core Workflow

1. Identify the artifact type: feature spec, ADR, implementation plan, migration plan, refactor plan, test plan, or mixed document.
2. Read the target artifact and the nearest project instructions first. Then inspect linked docs, templates, existing ADRs/specs, related code, tests, and recent diffs only when they are needed to judge correctness.
3. Preserve the user's intent. Treat the review as a risk-finding pass, not a rewrite request, unless the user explicitly asks for edits.
4. Check the artifact against its own goals, related artifacts, existing implementation, project conventions, security rules, data contracts, and test strategy.
5. Report findings first, ordered by severity. Include concrete file/line references when reviewing local files.
6. Separate confirmed problems from open questions, assumptions, and optional improvements.
7. If the user asks to apply fixes, update only the requested docs/plans and keep implementation code unchanged unless explicitly requested.

## Review Stance

- Prioritize contradictions, missing decisions, behavioral regressions, scope creep, hidden migration work, test gaps, security/privacy risks, and mismatches with existing architecture.
- Avoid blocking on wording preferences unless the wording creates ambiguity or future implementation risk.
- Prefer small, actionable findings over broad advice.
- When a plan is sound, say so clearly and call out residual risk or validation still needed.
- When evidence is incomplete, state what was inspected and what remains unverified.

## Output Shape

Use this order by default:

1. Findings: severity, location, issue, impact, and suggested correction.
2. Open questions: decisions the user or project owner must make.
3. Notes or assumptions: useful context that is not a defect.
4. Summary: short overall judgment and recommended next step.

Use word-based severity labels sparingly:

- Blocker: The plan is unsafe to execute or will likely break a critical workflow.
- Critical: The plan has a material correctness, security, data, migration, or contract risk.
- Major: The plan is likely to cause implementation churn, missed tests, or documentation drift.
- Minor: Clarity, maintainability, or polish issue.

## References

Read `references/review-checklists.md` when the review needs broader coverage or the artifact spans multiple concerns.

## Human-Led Development Context

Apply these additional checks only when the user or project adopts human-led, AI-assisted development. Preserve ordinary review behavior elsewhere.

- For the scope and risk of the change, check that requirements map to observable specifications, testable acceptance criteria, and implementation/verification tasks. Do not require separate documents for every small change.
- Spec normally covers external behavior; require further design decisions only where scale, complexity, or risk makes them necessary. Do not demand detailed internal design for every feature.
- Check that the human retains important requirements and design decisions, while implementation and tests may be delegated to AI. If TDD was selected, check its scope; otherwise assess the agreed verification plan without requiring TDD exceptions.
- Distinguish changes within approved Spec from changes to behavior, acceptance criteria, or design already recorded in Spec. The latter require updating Spec; purpose or scope changes return to Requirement.
- Check that quality evidence, unverified items, target version, and human approval state are explicit. Learning or understanding checks belong to optional learning support, not the quality gate. Do not invent approvals or force extra approvers for a self-approved project.
