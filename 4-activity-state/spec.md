# Rent-a-Gig UC-MUS-001 Activity Diagram Specification

## Process and scope

Model UC-MUS-001 from lab 3 spec in 3-sequence. One activity diagram covers four outcomes:

- successful Signup
- an existing duplicate
- capacity reached
- a unique-constraint race

The diagram represents one request. Cross-request concurrency is described in prose, not drawn.

Use exactly these six swimlanes, matching the sequence diagram participants:

- **Musician** - submits a Signup request and receives its result.
- **WebClient** - forwards the request and displays the response.
- **SignupController** - receives the request, delegates processing, and returns the result.
- **SignupService** - validates the request and creates the Signup. Repository operations appear as actions in this lane.
- **NotificationService** - records email and site Notifications. Repository operations appear as actions in this lane.
- **Email Service** - handles the email delivery request.

## Main process and branches

1. Musician submits a Signup request. WebClient forwards it to SignupController, which delegates to SignupService.
2. SignupService loads the required Musician and Event data and checks for an existing Signup for that pair. If one exists, the request is rejected as a duplicate.
3. Otherwise, SignupService performs one atomic capacity-aware creation action, such as `createIfUniqueAndCapacityAvailable(...)`. Its outcomes are:
   - **Created** - continue to notifications.
   - **CapacityReached** - reject the request; do not create Notifications.
   - **UniqueConstraintViolation** - reject as a duplicate; this represents a competing request winning the uniqueness race.
4. After successful creation, notification processing runs in a fork/join with two independent branches:
   - **Email:** NotificationService calls `sendEmail(...)`. A successful result produces one email Notification with status "sent". An explicit failure or no response before the `EMAIL_RESPONSE_TIMEOUT` parameter produces one email Notification with status "failed". No numeric timeout value is specified.
   - **Site:** NotificationService independently records one site Notification.
5. An email failure does not roll back the Signup or change its successful outcome. SignupController returns success, and WebClient displays confirmation to the Musician.

For concurrent requests, the atomic creation operation and uniqueness constraint prevent capacity from being exceeded and prevent duplicate Signups. The diagram does not model request scheduling or competing actors.

The focused email-failure/retry-policy iteration and its ADR are in [iterations/](iterations/README.md) and [adr/](adr/001-signup-email-failure-policy.md). The no-automatic-retry behavior is retained from this draft as an **ASSUMPTION** pending owner confirmation.

## Modeling form and messages

Use exactly one PlantUML activity diagram as the canonical representation, with its rendered image in render/. Activity notation represents the workflow, its alternative outcomes, and the independent notification branches in one view. Do not create a second notation for the primary process.

Inter-lane messages must correspond to the existing sequence interactions: `submitSignup(...)`, `createSignupRequest(...)`, `createSignup(...)`, `notifyBandOfSignup(...)`, and `sendEmail(...)`. The email result ("sent" or "failed") is the outcome of the existing `sendEmail(...)` interaction; no additional retry interaction is introduced. Lab 3 artifacts remain unchanged.

## Acceptance criteria

- Exactly one canonical PlantUML activity diagram and its rendered image.
- Exactly the six specified swimlanes; no repository swimlanes.
- All four Signup outcomes are distinguishable.
- Capacity-aware creation is represented as one atomic action.
- Email and site Notifications are recorded independently after successful creation.
- Exactly one email Notification is recorded per Signup, with its final "sent" or "failed" status.
- Email delivery is attempted once under the no-retry **ASSUMPTION**; failure or no response before `EMAIL_RESPONSE_TIMEOUT` does not roll back Signup.
- The Musician receives Signup confirmation regardless of the email outcome.

## Assumptions made

- `EMAIL_RESPONSE_TIMEOUT` is the response deadline parameter for the `sendEmail(...)` call; its value is not specified. No response by that deadline is treated as failure by NotificationService.
- Failures while persisting Notification records are outside the scope of this process model.
