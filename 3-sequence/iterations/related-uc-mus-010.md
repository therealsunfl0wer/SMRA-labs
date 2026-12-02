# Related Use Case — UC-MUS-010: Cancel Signup

## Scope boundary

UC-MUS-010 is related to the selected UC-MUS-001 because both concern a Signup and FR-008 notification behavior. It remains a separate use case: a cancellation request does not belong to any UC-MUS-001 signup-creation scenario. These two supporting scenarios define only the cancellation behavior needed to trace FR-008; they do not broaden the primary laboratory scope to other use cases.

- **Primary actor**: Musician
- **Preconditions**: The Musician has an existing Signup and is authorized to cancel that Signup.
- **Related requirement**: FR-008 — notify the Band by email and on the site when a Signup is created or deleted, recording one Notification per channel.
- **Outcome on success**: The Band has one Notification per channel and the Signup is deleted.
- **Explicit failure rule for this iteration**: If Email Service fails during cancellation, the Signup is not deleted. The site Notification remains stored, an email Notification is stored with status failed, and no automatic retry is scheduled.

## Scenario R-01 — Musician cancels a Signup successfully

**Participants**: Musician, WebClient, SignupController, SignupService, SignupRepository, EventRepository, NotificationService, BandRepository, NotificationRepository, Email Service.

**Steps**:

1. The Musician selects an existing Signup and requests cancellation.
2. WebClient sends the request to SignupController, which calls cancelSignup() on SignupService.
3. SignupService loads the Signup and verifies that it belongs to the requesting Musician.
4. SignupService loads the related Event and its owning Band.
5. NotificationService records a site Notification containing signup_id, band_id, and event_id.
6. NotificationService sends the email to the owning Band through Email Service. On successful delivery, it records an email Notification with status sent.
7. After both channel records have been persisted, SignupService deletes the Signup.
8. SignupService returns the successful cancellation result and WebClient confirms it to the Musician.

## Scenario R-02 — Email delivery failure prevents Signup cancellation

**Participants**: Musician, WebClient, SignupController, SignupService, SignupRepository, EventRepository, NotificationService, BandRepository, NotificationRepository, Email Service.

**Steps**:

1. The Musician requests cancellation of an existing Signup.
2. WebClient sends the request to SignupController, which calls cancelSignup() on SignupService.
3. SignupService loads the Signup, verifies ownership, and loads the related Event and owning Band.
4. NotificationService records the site Notification with signup_id, band_id, and event_id.
5. Email Service reports a delivery failure.
6. NotificationService records the email Notification with status failed.
7. SignupService does not delete the Signup and returns a cancellation-failed result.
8. WebClient informs the Musician that the Signup remains active. The system does not schedule an automatic retry.

## Historical Notification context

A Notification must remain meaningful after a successful Signup deletion. Therefore, Notification.signup_id is nullable and uses ON DELETE SET NULL; Notification.band_id and Notification.event_id retain the recipient and Event context. This is reflected in [er-spec-update.md](er-spec-update.md) and [erDiagram.mmd](erDiagram.mmd).
