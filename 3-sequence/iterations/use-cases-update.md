# Use-Case Iterations for Task 3

This focused iteration deepens UC-MUS-001 and records UC-MUS-010 only as a related, separate flow. Other use cases from the Task 2 catalogue are outside this laboratory's active scope. The original Task 2 catalogue remains unchanged.

## UC-MUS-001: Sign Up for Event — primary scope

- **Primary actor**: Musician.
- **Preconditions**: Musician is registered; Event exists and is published.
- **Main success flow**:
  1. Musician submits a Signup request and may provide additional information.
  2. The system loads the Musician and published Event, checks the unique Musician-Event pair, and performs atomic capacity-aware creation.
  3. The system creates one Signup.
  4. The system notifies the Band that owns the Event by email and on the site, recording one Notification per channel.
  5. The system returns confirmation.
- **Postconditions**: Signup exists; the owning Band has one Notification per channel.
- **Extensions**: Existing Signup and uniqueness conflict are rejected; a full Event is rejected; concurrent requests cannot exceed Event.capacity.

## UC-MUS-010: Cancel Signup — related scope only

UC-MUS-010 remains a distinct use case and is not an extension of UC-MUS-001.

- **Primary actor**: Musician.
- **Preconditions**: Musician owns an existing Signup.
- **Main success flow**:
  1. Musician requests cancellation of the Signup.
  2. The system verifies ownership and loads the Event's owning Band.
  3. The system records a site Notification and sends an email Notification to the Band under FR-008.
  4. After both channel records are persisted, the system deletes the Signup.
- **Email delivery failure**: The site Notification remains persisted, the email Notification is recorded with status failed, the Signup is not deleted, and the cancellation request fails. Automatic retries are not scheduled.

## Supporting Notification and persistence rules

- Every Notification includes band_id and event_id, preserving recipient and Event context.
- Notification.signup_id is nullable and uses ON DELETE SET NULL; successful Signup deletion must not delete historical Notifications.
- Notification statuses used by these flows are sent and failed for email, and recorded for site notifications.
- UC-MUS-001 and UC-MUS-010 have separate scenario identifiers, Gherkin features, and sequence diagrams.
