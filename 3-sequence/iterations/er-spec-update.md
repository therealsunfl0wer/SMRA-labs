# Entity-Relationship Specification Update for Task 3

This focused iteration supersedes the Task 1 Notification definition for the Signup notification flows used by UC-MUS-001 and the related UC-MUS-010 cancellation flow. The original Task 1 files remain unchanged.

## Notification

| Attribute | Definition |
| --- | --- |
| id | Integer primary key |
| signup_id | Nullable integer FK to Signup.id; use ON DELETE SET NULL |
| band_id | Required integer FK to Band.id; retains the notified Band |
| event_id | Required integer FK to Event.id; retains the Event context |
| channel | email or site; one record per channel for each notification event |
| status | Email status is sent or failed; a site Notification has status recorded |

## Relationships and deletion behavior

- One Signup may trigger zero or many Notifications. A Notification may reference zero or one Signup because the Signup can later be deleted.
- One Band receives zero or many Notifications; every Notification references its recipient Band.
- One Event is the context for zero or many Notifications; every Notification references its Event.
- Deleting a Signup sets only Notification.signup_id to NULL. It does not delete the Notification. band_id and event_id preserve the recipient and Event context.
- The cancellation workflow records the site Notification and the email delivery outcome before deleting the Signup. If Email Service fails, the email Notification is still recorded with status failed and the Signup is retained.

## Rationale and boundary

A non-null Signup FK with cascading deletion would erase the notification history when UC-MUS-010 succeeds. Restricting deletion would block cancellation. A nullable FK with ON DELETE SET NULL, plus required band_id and event_id, preserves the history without retaining a deleted Signup as a live entity reference.

This iteration does not define deletion behavior for Band or Event records; that policy is outside the selected and related flows in this laboratory.
