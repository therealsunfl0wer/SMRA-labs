# Task 3 Artifact Audit

## Scope and source priority

The current Task 3 specification [spec.md](spec.md) focuses on UC-MUS-001: Sign Up for Event. It defines four primary scenarios and no other primary use cases.

UC-MUS-010: Cancel Signup is a related but separate use case. Because FR-008 covers both Signup creation and deletion, its two supporting cancellation scenarios are isolated in [iterations/related-uc-mus-010.md](iterations/related-uc-mus-010.md), [iterations/related-uc-mus-010.feature](iterations/related-uc-mus-010.feature), and [diagrams/related-uc-mus-010](diagrams/related-uc-mus-010/). Cancellation is not modelled as an alternative path inside UC-MUS-001.

The original Task 1 and Task 2 files remain unchanged. Task 3-aligned replacements are recorded under [iterations/](iterations/).

## Active scenario-to-diagram coverage

| Scope | Scenario | Canonical sequence diagram |
| --- | --- | --- |
| UC-MUS-001 | 01 — Successful Signup | [scenario-01-signup-success.mmd](diagrams/scenario-01-signup-success.mmd) |
| UC-MUS-001 | 02 — Duplicate Signup rejected | [scenario-02-duplicate-signup-rejected.mmd](diagrams/scenario-02-duplicate-signup-rejected.mmd) |
| UC-MUS-001 | 03 — Event capacity reached | [scenario-03-event-full-rejected.mmd](diagrams/scenario-03-event-full-rejected.mmd) |
| UC-MUS-001 | 04 — Concurrent requests at capacity | [scenario-04-concurrent-signups-capacity.mmd](diagrams/scenario-04-concurrent-signups-capacity.mmd) |
| Related UC-MUS-010 | R-01 — Successful cancellation | [scenario-01-cancel-signup.mmd](diagrams/related-uc-mus-010/scenario-01-cancel-signup.mmd) |
| Related UC-MUS-010 | R-02 — Email failure prevents cancellation | [scenario-02-cancel-signup-email-failure.mmd](diagrams/related-uc-mus-010/scenario-02-cancel-signup-email-failure.mmd) |

Every Gherkin scenario in the active files has exactly one canonical Mermaid diagram. The four UC-MUS-001 scenarios are the assessed deep-dive; the two UC-MUS-010 scenarios are explicitly tagged and kept separate.

## Findings, fixes, and affected files

### 1. The specification covered 15 scenarios across unrelated use cases

**Initial problem:** The previous spec.md mixed Event publication, Release creation, Band and Musician profile management, genre search, Event cancellation, administration, and Signup scenarios. This contradicted the selected UC-MUS-001 deep-dive. Some scenarios also represented actors or behavior outside the selected scope.

**Fix:** Replaced the specification with UC-MUS-001 only; retained the four requested Signup scenarios. Moved only the FR-008-related UC-MUS-010 cancellation behavior to a separate supporting file and feature. Removed the other whole-system diagrams from the active diagram set.

**Files:** spec.md, iterations/scenarios.feature, iterations/related-uc-mus-010.md, iterations/related-uc-mus-010.feature, diagrams/*.mmd, diagrams/related-uc-mus-010/*.mmd.

### 2. Notification history was coupled to a Signup that is deleted

**Initial problem:** Notification had a non-null signup_id, while UC-MUS-010 deletes the Signup after notifying its owning Band. A cascading delete would erase the Notification history; a restrictive FK would block cancellation.

**Fix:** Made Notification.signup_id nullable with ON DELETE SET NULL, and added required band_id and event_id references. These preserve the notified Band and Event context after Signup deletion. The Task 3 ER iteration and its focused prose specification now describe the same model.

**Files:** iterations/erDiagram.mmd, iterations/er-spec-update.md, iterations/README.md, iterations/related-uc-mus-010.md.

### 3. Email failure during Signup cancellation had no defined outcome

**Initial problem:** The prior audit identified no delivery-failure policy. Without one, the sequence could delete a Signup even though the Band had not received the required email.

**Fix:** Applied the owner's explicit rule: persist the site Notification first; if Email Service fails, persist the email Notification with status failed, retain the Signup, fail the cancellation request, and schedule no automatic retry. On success, record the email Notification as sent before deleting the Signup. The Gherkin and sequence diagrams cover both outcomes.

**Files:** iterations/requirements-update.md, iterations/use-cases-update.md, iterations/related-uc-mus-010.md, iterations/related-uc-mus-010.feature, iterations/erDiagram.mmd, iterations/er-spec-update.md, diagrams/related-uc-mus-010/*.mmd.

## Sequence semantics and participants

- Duplicate and capacity errors use break fragments because those paths terminate the request; they are not modelled as ordinary alt branches that imply continuation.
- alt represents mutually exclusive successful outcomes in the concurrent-capacity scenario and channel-specific handling in the cancellation flows.
- opt represents optional Signup information and the path that proceeds after an initial duplicate check; loop iterates over the two required notification channels in the related cancellation flows; par represents concurrent Signup requests or independent notification channels where shown.
- Activation bars span combined fragments when a participant remains active; branch-local participants are activated and deactivated within their branch.
- Musician, Band, Event, Signup, and Notification are persistent domain entities. Repositories, controllers, services, and WebClient are interaction/persistence layers. Email Service is external.

## Explicitly excluded prior findings

- The Administrator scenario was removed; it is not needed to restore an Administrator actor to the Task 2 actor catalogue.
- Release-publication notification behavior was removed from active scope because it was not required by the selected UC.
- The former 15-scenario whole-system matrix and its PNG renders are no longer the active Task 3 deliverables.
- No database vendor, isolation level, or automatic retry mechanism is prescribed.

## Validation

- Scope, Gherkin, ER references, and canonical diagram inventory were cross-checked against one another.
- Every active scenario has one .mmd source file and action-style messages.
- Mermaid CLI was not available in the execution environment, so a renderer-based syntax check could not be run. The files were reviewed for Mermaid sequence/ER structure and combined-fragment delimiters; this is not represented as a successful render.
- Original Task 1 and Task 2 files were not modified.
