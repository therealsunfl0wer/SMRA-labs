# Requirements Updates for the Signup Flows

This file records only the requirements needed for the selected UC-MUS-001 and its separately scoped related use case UC-MUS-010. The original Task 2 requirements remain unchanged.

## Source requirements and Task 3-aligned wording

| Source requirement | Task 3-aligned wording |
| --- | --- |
| FR-002 | The system shall allow a Musician to create a Signup for a published Event. |
| FR-003 | The system shall prevent more than one Signup for the same Musician-Event pair. |
| FR-008 | When a Signup is created or deleted, the system shall notify the Band that owns the Event by email and on the site, recording one Notification per channel. |
| FR-009 | If the number of Signups for an Event equals Event.capacity, the system shall reject a new Signup with Event full. |
| EARS-NF-002 | Concurrent Signup operations shall not corrupt data or allow the number of Signups to exceed Event.capacity. |

## Explicit cancellation failure behavior

For the related UC-MUS-010 flow, this iteration applies the owner's explicit rule to FR-008 delivery:

- The site Notification is persisted before the email-delivery attempt.
- When Email Service accepts the email, the email Notification is recorded with status sent; the Signup may then be deleted.
- When Email Service reports failure, the email Notification is recorded with status failed; the Signup is not deleted and the cancellation request fails.
- No automatic retry is scheduled.

The failure rule is a specified cancellation outcome, not a new general retry policy. The primary UC-MUS-001 scope remains Signup creation; UC-MUS-010 scenarios are kept in a separate feature and separate diagrams.
