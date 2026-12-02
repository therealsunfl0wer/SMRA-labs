# Iterations from Previous Labs

This directory contains focused Task 1 and Task 2 iterations required by the Task 3 sequence model. Original Task 1 and Task 2 submissions remain unchanged.

## Active scope

The primary laboratory scope is **UC-MUS-001: Sign Up for Event**, with four scenarios in [scenarios.feature](scenarios.feature) and four canonical sequence diagrams in [../diagrams](../diagrams/).

**UC-MUS-010: Cancel Signup** is included only as a related, separate flow because FR-008 also covers Signup deletion. It has its own description, Gherkin feature, and two diagrams under [../diagrams/related-uc-mus-010](../diagrams/related-uc-mus-010/). It is not mixed into UC-MUS-001.

All other use cases and their former whole-system diagrams are outside active scope.

## Iterated artifacts

- [er-spec-update.md](er-spec-update.md) — focused update to the Task 1 Notification entity and relationships.
- [erDiagram.mmd](erDiagram.mmd) — Task 3-aligned ER diagram.
- [requirements-update.md](requirements-update.md) — source requirement traceability for signup, duplicate prevention, capacity, notifications, and concurrency.
- [use-cases-update.md](use-cases-update.md) — primary UC-MUS-001 and a separate supporting UC-MUS-010 boundary.
- [scenarios.feature](scenarios.feature) — four active UC-MUS-001 scenarios.
- [related-uc-mus-010.feature](related-uc-mus-010.feature) — two supporting UC-MUS-010 cancellation scenarios.

## Modeling rules

- A Musician may have at most one Signup for an Event: UNIQUE(Signup.event_id, Signup.musician_id).
- Capacity-aware Signup creation is atomic; no database vendor or isolation level is prescribed.
- A Signup cancellation is not a Signup-creation scenario.
- A Notification is stored once per channel (email or site).
- Notification.signup_id is nullable and uses ON DELETE SET NULL; required band_id and event_id retain recipient and Event context after Signup deletion.
- Email Notification status is sent or failed; site Notification status is recorded.
- If Email Service fails during UC-MUS-010 cancellation, the site Notification remains, an email Notification with status failed is stored, the Signup remains, and no automatic retry is scheduled.

## Decision and validation policy

No new ADR is introduced for direct updates that implement the current specification and the owner's explicit cancellation-failure rule. Existing ADRs remain historical records. Mermaid source is canonical; rendered images are not required by the repository conventions.
