# Code Review Checklists

Use these checklists selectively. Load only the sections relevant to the change under review.

## Cross-Cutting

- Does the change preserve existing user-visible behavior unless the request explicitly changes it?
- Are boundary cases covered: empty input, null/undefined, missing records, duplicate records, partial failures, time zones, and permissions?
- Are errors handled at the layer where they can be translated into useful user or API feedback?
- Are logs, exceptions, and UI messages free of secrets and unnecessary personal data?
- Does the change avoid broad refactors or churn unrelated to the requested behavior?
- Are docs, generated types, fixtures, and tests updated when contracts change?

## Backend Python / FastAPI

- Validate request schemas, response schemas, status codes, and error shapes against callers and tests.
- Check service/repository boundaries: repositories should not hide external API calls or business orchestration.
- Check transaction boundaries, idempotency, and rollback behavior for multi-step writes.
- Verify migrations match SQLAlchemy models and that existing data can migrate safely.
- Watch for look-ahead bias or date alignment bugs in trading and backtest logic.
- Confirm external API failures, cache misses, and stale data paths are explicit and testable.

## Frontend React / TypeScript

- Check state ownership: input draft state, confirmed state, server state, and derived display state should not drift.
- Confirm API payloads match backend schemas and that errors/loading/empty states remain usable.
- Check controlled components, memoization dependencies, query invalidation, and stale closures.
- Verify responsive layout, table overflow, sticky elements, keyboard interaction, and accessible labels for changed UI.
- Ensure tests interact with UI in a realistic way instead of only asserting implementation details.

## Database / Persistence

- Confirm primary keys, uniqueness, indexes, foreign keys, cascade behavior, and nullable fields match the domain.
- Check whether writes are safe under repeated requests or concurrent requests.
- Ensure API JSON avoids JavaScript unsafe integer issues when returning large numeric IDs.
- Verify seed data and integration tests do not depend on global database state or ordering.

## Tests

- Prefer focused tests that would fail on the reviewed bug or regression.
- Separate unit, integration, mock E2E, and real backend/DB E2E concerns.
- Watch for tests that pass while hiding proxy errors, unhandled promise rejections, or console errors.
- Do not require new tests for pure docs or mechanical formatting changes unless behavior changed.
