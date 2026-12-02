# Rent-a-Gig Sequence Specification

## Scope

This laboratory models **UC-MUS-001: Sign Up for Event** in depth. Its active scenarios cover successful signup, duplicate rejection, capacity rejection, and concurrent requests at the capacity boundary.

**UC-MUS-010: Cancel Signup** is a related use case, not an extension scenario of UC-MUS-001. Its narrowly scoped supporting flows are documented separately in [iterations/related-uc-mus-010.md](iterations/related-uc-mus-010.md) and tagged separately in Gherkin. No other use cases are in the active scope.

## UC-MUS-001: Sign Up for Event

- **Primary actor**: Musician
- **Supporting systems**: WebClient, SignupController, SignupService, repositories, NotificationService, Email Service
- **Preconditions**: The Musician is registered; the target Event exists and has status published.
- **Trigger**: The Musician submits a signup request for the Event.
- **Postconditions on success**: One Signup links the Musician to the Event. The owning Band receives a notification by email and on the site, with one Notification record per channel.
- **Related requirements**: FR-002, FR-003, FR-008, FR-009; EARS-NF-002 for concurrent operations.

### Business rules

1. A Musician may have at most one Signup for a given Event. The pair (Signup.musician_id, Signup.event_id) is unique.
2. The number of Signups for an Event must not exceed Event.capacity.
3. Capacity validation and Signup creation must be one atomic capacity-aware operation; concurrent requests must not overbook the Event.
4. A successful Signup triggers one email Notification and one site Notification for the Band that owns the Event.

### Scenario 01 — Musician signs up successfully

**Participants**: Musician, WebClient, SignupController, SignupService, MusicianRepository, EventRepository, SignupRepository, NotificationService, BandRepository, NotificationRepository, Email Service.

**Steps**:

1. The Musician submits a Signup request for a published Event and may include optional additional information.
2. WebClient sends the request to SignupController, which calls createSignup() on SignupService.
3. SignupService loads the Musician and the published Event, including its owning Band and capacity.
4. SignupService checks that no Signup already exists for this Musician-Event pair.
5. SignupService asks SignupRepository to create the Signup only if capacity remains available.
6. SignupService asks NotificationService to notify the owning Band. NotificationService loads the Band's email address.
7. NotificationService sends the email through Email Service and records an email Notification with status sent; it also records a site Notification with status recorded. Exactly one Notification is stored per channel.
8. SignupService returns the created Signup; WebClient displays the confirmation.

### Scenario 02 — Duplicate Signup is rejected

**Participants**: Musician, WebClient, SignupController, SignupService, MusicianRepository, EventRepository, SignupRepository.

**Steps**:

1. The Musician submits a Signup request for an Event.
2. WebClient forwards the request to SignupController, which calls createSignup() on SignupService.
3. SignupService loads the Musician and the published Event.
4. SignupService checks for an existing Signup for the same Musician-Event pair.
5. If a matching Signup exists, the request is rejected with "Already signed up for this event"; no new Signup or Notification is created.
6. If the initial check found no Signup but another concurrent request wins the insert, the unique Musician-Event constraint rejects this insert and the same error is returned.

### Scenario 03 — Signup is rejected when Event capacity is reached

**Participants**: Musician, WebClient, SignupController, SignupService, EventRepository, SignupRepository.

**Steps**:

1. The Musician submits a Signup request for a published Event.
2. WebClient forwards the request to SignupController, which calls createSignup() on SignupService.
3. SignupService loads the Event and its capacity and checks that no duplicate Signup exists.
4. SignupService asks SignupRepository to execute the atomic capacity-aware creation operation.
5. When the current Signup count has reached Event capacity, SignupRepository returns CapacityReached.
6. SignupService returns Event full; WebClient displays the rejection. No Signup or Band Notification is created.

### Scenario 04 — Concurrent Signups cannot exceed Event capacity

**Participants**: Musician A, Musician B, WebClient A, WebClient B, SignupController A, SignupController B, SignupService A, SignupService B, EventRepository, SignupRepository, NotificationService, BandRepository, NotificationRepository, Email Service.

**Steps**:

1. A published Event has capacity 5 and already has 4 Signups. Musician A and Musician B submit Signup requests at the same time.
2. Both requests load the published Event and its capacity.
3. Both requests attempt the atomic capacity-aware Signup creation operation.
4. Exactly one operation creates the final Signup. The other returns CapacityReached.
5. The successful request notifies the owning Band by email and on the site, then returns a confirmation to its Musician.
6. The rejected request returns Event full to the other Musician. The Event ends with exactly 5 Signups.

## Related-use-case boundary

UC-MUS-010 is kept separate: cancelling an existing Signup is not modelled as a branch of creating one. Its success and email-delivery-failure scenarios have their own participants, steps, Gherkin feature, and sequence diagrams under [iterations/related-uc-mus-010.md](iterations/related-uc-mus-010.md).
