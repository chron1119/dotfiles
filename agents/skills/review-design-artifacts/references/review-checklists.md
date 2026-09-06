# Review Checklists

Use only the sections relevant to the artifact under review.

## Feature Specs

- Goal: The user problem, target workflow, and non-goals are explicit.
- Scope: MVP, current limitations, future improvements, and out-of-scope items are separated.
- Existing behavior: The spec distinguishes current implementation from desired behavior.
- Contracts: API payloads, data models, validation rules, error states, and UI states are concrete enough to implement.
- Dependencies: External APIs, background jobs, persistence, authentication, and configuration needs are named.
- Observability: Logs, user-visible errors, metrics, or debug affordances are covered when failures matter.
- Compatibility: Existing routes, schemas, saved data, URLs, exports, and tests are not silently broken.
- Documentation drift: Related feature docs, ADRs, README/development docs, and templates are identified for update.

## ADRs

- Decision: The chosen option is stated as a decision, not only as discussion.
- Context: The constraints and forces that make the decision necessary are clear.
- Options: Meaningful alternatives and tradeoffs are included, including the cost of doing nothing.
- Consequences: Benefits, drawbacks, follow-up work, migration cost, and operational impact are explicit.
- Reversibility: The ADR says when to revisit the decision or what would invalidate it.
- Consistency: The decision does not conflict with existing ADRs, architecture docs, security rules, or project conventions.
- Scope: The ADR does not smuggle implementation tasks that belong in a feature spec or implementation plan.

## Implementation Plans

- Sequence: The order reduces risk and creates reviewable increments.
- Boundaries: Files, layers, APIs, tests, docs, and migration scripts are assigned to clear steps.
- Contracts first: Shared schemas/types/API contracts are updated before consumers depend on them.
- Data changes: Migrations, backfills, seed data, rollback posture, and local/dev data impact are covered.
- Tests: Unit, integration, E2E, fixture, and manual checks match the risk and changed behavior.
- Validation: Commands are concrete and aligned with the repository's documented quality checks.
- Rollout: Feature flags, compatibility windows, and cleanup steps are included when needed.
- Stop points: The plan has natural checkpoints where partial work can be reviewed safely.

## Cross-Artifact Consistency

- Terms and labels match across UI copy, API names, database fields, docs, and tests.
- Feature specs and ADRs agree on what is decided, deferred, or intentionally unsupported.
- Implementation plans update the docs they rely on, rather than leaving stale TODOs.
- Requirements do not depend on unavailable data, credentials, external services, or manual setup.
- Plans respect repository-specific instructions such as secret handling, environment configuration, and commit conventions.

## Frontend/UI Plans

- Main workflow is usable on the first screen without relying on explanatory text.
- Loading, empty, error, success, and partial-failure states are specified.
- State ownership is clear: local input state, confirmed execution state, cached server state, and URL state are not conflated.
- Existing controls and accessibility patterns remain consistent.
- Visual mockups are not treated as source of truth when implementation already exists unless the plan says why.

## Backend/Data Plans

- Responsibilities are assigned to the correct layer: route/schema/service/repository/provider/job.
- Persistence and external API access are separated where useful.
- Validation errors and domain errors are represented intentionally.
- Transactions, idempotency, concurrency, uniqueness, and pagination are considered when data can be modified or listed.
- Secret values are injected externally and not documented as hardcoded examples.

## Quant/Backtest Plans

- The plan distinguishes analysis support from automated trading or investment advice.
- Symbols, exchanges, calendars, market segments, and data source quirks are handled explicitly.
- Metrics define formulas, assumptions, cost/slippage handling, and missing-data behavior.
- Backtest and screener behavior stay consistent when they share strategy parameters.
- Test data is deterministic enough to avoid relying on live market data.
