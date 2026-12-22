# Lab 4 Activity Diagram Audit

## Scope and source priority

The canonical process is UC-MUS-001, Sign Up for Event, in [activity-sign-up-for-event.puml](activity-sign-up-for-event.puml), rendered to [activity-sign-up-for-event.png](render/activity-sign-up-for-event.png). It covers one request and the four Task 3 outcomes: success, existing duplicate, capacity reached, and uniqueness-constraint race. Cross-request concurrency is explained here, not drawn as a second actor path.

The primary interaction model uses exactly the six requested swimlanes: Musician, WebClient, SignupController, SignupService, NotificationService, and Email Service. Repository operations are actions in their calling service lane. The separate sequence diagram under [iterations/](iterations/README.md) is a focused iteration for email failure/timeout, as required; it is not a second canonical process diagram.

## Transition completeness and reachability

| Condition / outcome | Process transition | Reachability evidence |
| --- | --- | --- |
| A matching Signup exists at the initial check | Set `ALREADY_SIGNED_UP`; return rejection; create no Signup or Notifications | Task 3 Scenario 02 |
| Initial check is clear; atomic creation returns `Created` | Keep Signup; run email and site Notification branches; return confirmation | Task 3 Scenario 01 |
| Atomic creation returns `CapacityReached` | Set `EVENT_FULL`; return rejection; create no Notifications | Task 3 Scenario 03 |
| Atomic creation returns `UniqueConstraintViolation` | Set `ALREADY_SIGNED_UP`; return duplicate rejection; create no Notifications | Task 3 Scenario 02, concurrent insert extension |
| Email delivery is accepted before `EMAIL_RESPONSE_TIMEOUT` | Record one email Notification with status `sent`; continue to confirmation | Task 3 Scenario 01 |
| Email Service reports failure | Record one email Notification with status `failed`; keep Signup and confirm Musician | Lab 4 iteration Scenario 1 |
| No email response arrives by `EMAIL_RESPONSE_TIMEOUT` | Treat as failure; record one email Notification with status `failed`; keep Signup and confirm Musician | Lab 4 iteration Scenario 2 |
| Site branch after Signup creation | Record one site Notification with status `recorded`, independent of email outcome | Task 3 Scenario 01; Lab 4 iteration |

Every listed process result has a path to the common request response. The email-failure and timeout paths remain successful Signup outcomes; they do not flow into duplicate or capacity rejection.

## Guard correctness

| Decision | Guards | Mutually exclusive? | Exhaustive? |
| --- | --- | --- | --- |
| Existing Signup check | Matching pair exists / does not exist | Yes | Yes, for the boolean repository result |
| Atomic create action | `Created` / `CapacityReached` / `UniqueConstraintViolation` | Yes, as distinct operation results | Yes for the three specified outcomes; other infrastructure errors are outside this model |
| Email result | Accepted before `EMAIL_RESPONSE_TIMEOUT` / explicit failure response / no response by `EMAIL_RESPONSE_TIMEOUT` | Yes, based on the single attempt's result and deadline | Yes for the specified Email Service contract; malformed/other responses are unspecified |
| Final request result | Signup created / Signup rejected | Yes | Yes for the modeled successful, duplicate, and full outcomes |

`EMAIL_RESPONSE_TIMEOUT` is only a parameter name. No numeric duration is assumed. The email result decision occurs after one `sendEmail(...)` attempt; the ADR marks no automatic retry as an assumption.

## Fork/join balance and Notification cardinality

There is one fork after successful Signup creation, with two branches: email delivery/recording and site Notification recording. Both branches reach the same join before `notificationsRecorded(...)` is returned. Each email alternative records exactly one email Notification (`sent` or `failed`), including timeout; the site branch records exactly one site Notification. No Notification branch runs for duplicate, capacity, or uniqueness-race rejection.

An email failure does not undo the Signup or change the Musician's confirmation. A missing or failed email response is represented as an email Notification status, not as a failure of Signup creation.

## Inter-lane message inventory

The table covers every inter-lane request/response represented by the activity diagram. Repository operations are intentionally not separate lanes/messages: per the assignment they appear as actions in SignupService or NotificationService.

| Message | Sender | Receiver | What the process does without a response |
| --- | --- | --- | --- |
| `submitSignup(eventId, info)` | Musician | WebClient | No missing-request response behavior is specified; the modeled process begins when the request is received. |
| `createSignupRequest(eventId, info)` | WebClient | SignupController | The normal response is returned after service processing; transport timeout/retry behavior is unspecified. |
| `createSignup(musicianId, eventId, info)` | SignupController | SignupService | The three specified creation results determine the flow. Other service failures or missing responses are outside scope. |
| `notifyBandOfSignup(signupId, bandId, eventId)` | SignupService | NotificationService | Email failure is handled within NotificationService and does not roll back Signup. A missing service response for non-email causes is unspecified. |
| `sendEmail(Band.email, signupNotice)` | NotificationService | Email Service | If no response arrives before `EMAIL_RESPONSE_TIMEOUT`, record one email Notification as `failed`; keep Signup; do not retry under the stated assumption. |
| `deliveryAccepted(messageId)` | Email Service | NotificationService | If this response is absent by the deadline, use the timeout failure path. |
| `deliveryFailed(reason)` | Email Service | NotificationService | Record the email Notification as `failed`; do not roll back Signup. If no failure response arrives, the timeout path applies. |
| `notificationsRecorded(emailStatus, siteStatus)` | NotificationService | SignupService | The Signup remains created even when `emailStatus=failed`. A missing response due to non-email causes is unspecified. |
| `SignupCreated(signupId)` or `SignupRejected(reason)` | SignupService | SignupController | Missing service response handling is unspecified. |
| `201 Created` or `409 Conflict` | SignupController | WebClient | Client transport timeout behavior is unspecified. |
| `showSignupConfirmation()` or `showError(...)` | WebClient | Musician | This is the final presentation action; no response is expected. |

No behavior is invented for absent responses on non-email messages. The requirements explicitly define the email absence case; other transport, repository, and notification-persistence failures remain outside the selected process.

## Reconciliation with Task 2 and Task 3

### Task 2: UC-MUS-001 and EARS

- The registered Musician and published Event preconditions are preserved.
- The success outcome creates a Signup and triggers email and site Notifications, consistent with UC-MUS-001 and EARS-EV-008.
- Existing duplicate and full-Event extensions remain rejection paths, consistent with UC-MUS-001, EARS-IF-001, and EARS-IF-002.
- The Task 2 use case says the Band receives email and site Notifications. The Lab 4 failure delta clarifies that on email failure the email channel is recorded as `failed`; successful receipt by the Band is not guaranteed. This is a focused iteration; Task 2 source files are unchanged.

### Task 3: Scenarios 01-04

- Scenario 01's endpoint messages and `notifyBandOfSignup(...)` / `sendEmail(...)` interactions are represented. The email-success and independent site paths remain.
- Scenario 02's initial duplicate and unique-constraint race both produce `ALREADY_SIGNED_UP`, with no Notification.
- Scenario 03's `CapacityReached` result produces `EVENT_FULL`, with no Signup Notification.
- Scenario 04 guarantees exactly one winner for the final capacity slot and one capacity rejection. The activity models an individual request; the cross-request arbitration is stated in prose rather than drawn.
- The activity combines the differing repository operation spellings into one atomic action, `createIfUniqueAndCapacityAvailable(...)`, with the specified three outcomes. No Lab 3 diagram was changed.
- The added email failure/timeout behavior is isolated under Lab 4 iterations and has its own focused sequence diagram and Gherkin scenarios.

## Top three real discrepancies

1. **Task 2's unconditional email-received postcondition does not define delivery failure.** The Lab 4 decision requires Signup retention and a `failed` email Notification when Email Service fails or times out, so actual Band receipt cannot be guaranteed in that outcome. The focused use-case/requirements iteration explicitly scopes this refinement to the failure path.
2. **Task 3 uses different names/semantics for atomic creation.** Scenarios 01, 03, and 04 name `createIfCapacityAvailable(...)`, while Scenario 02 uses `createIfUniqueAndCapacityAvailable(...)` for the uniqueness race. The activity presents one atomic action covering both constraints and their outcomes; the original sequence files remain untouched.
3. **The existing Lab 4 draft hard-coded a 5-second timeout.** The current instruction says not to invent a timeout value, so the spec now uses `EMAIL_RESPONSE_TIMEOUT` without a numeric value. This is a Lab 4 correction; no earlier lab file changed.

## Validation

- PlantUML **did run**: PlantUML 1.2026.10 was invoked locally through its Java JAR. Rendering exited successfully with no error output and generated the PNG. The separate `-checkonly` command also exited 0.
- The generated image is a 4096 x 2168 PNG.
- The focused Mermaid sequence was rendered with Mermaid CLI to a temporary PNG (784 x 572); the initial validation found and corrected note punctuation and activation-bar placement. The final render succeeded.
- The Gherkin and Markdown were cross-checked against the listed paths, actor lanes, message names, and notification outcomes. No labs 1-3 source file was changed.
