# ADR 001: Email Failure Policy for Signup Creation

## Status

Accepted as an **ASSUMPTION** for this Lab 4 model, pending owner confirmation. The no-automatic-retry choice follows the existing Lab 4 draft; this decision does not change the explicit requirement to keep the Signup and record the final email outcome.

## Context

UC-MUS-001 creates a Signup and triggers email and site Notifications. The process must retain the Signup if Email Service fails or does not respond before `EMAIL_RESPONSE_TIMEOUT`; it must record exactly one email Notification with the final outcome, and the site Notification runs independently. No numeric timeout value is specified.

The policy for delivery attempts has three possible approaches. The chosen policy must not imply a Signup rollback or make the Musician's confirmation depend on email delivery.

## Decision drivers

- The Signup is not rolled back due to an email problem.
- Exactly one email Notification is recorded per Signup, with final status.
- The site Notification is recorded independently.
- Email failure or absence of response by `EMAIL_RESPONSE_TIMEOUT` is represented as status `failed`.
- Avoid adding retry state or duplicate-delivery semantics that are not required by the source scenarios.

## Considered options

### Option 1: Roll back the Signup on email failure

**Pros**

- Avoids leaving a Signup after email notification failure.
- Could appear to preserve an all-or-nothing outcome across Signup and email.

**Cons**

- Contradicts the required behavior that email problems do not roll back Signup creation.
- Couples the Musician's Signup result to an external system.
- A timeout may occur after the email was delivered, making rollback inconsistent with the Band's observed state.

### Option 2: Retry email, then keep the Signup

**Pros**

- May deliver the notification after a transient failure.
- Retains the Signup even if all attempts fail.

**Cons**

- Requires retry count, backoff, and retryable-failure rules that are not specified.
- A timeout can occur after successful delivery, so retrying may deliver duplicate emails.
- Requires defining when and how the single email Notification gets its final status across attempts.

### Option 3: Keep the Signup without retry

**Pros**

- Directly preserves the Signup and Musician confirmation regardless of email failure.
- Produces one final email Notification (`sent` or `failed`) per Signup.
- Avoids unspecified retry, duplicate-delivery, and timing policies.
- Keeps the independent site Notification branch straightforward.

**Cons**

- A transient email failure is not automatically recovered.
- The Band may not receive an email even though the Signup exists.

## Decision

Choose **Option 3: Keep the Signup without retry** as an **ASSUMPTION** for this deliverable. On accepted delivery, record one email Notification with status `sent`. On explicit failure or no response by `EMAIL_RESPONSE_TIMEOUT`, record one email Notification with status `failed`. Do not roll back the Signup, schedule an automatic retry, or alter the Musician's confirmation. Record the site Notification in its parallel branch.

## Consequences

- The canonical activity diagram models email and site Notification recording as parallel branches after Signup creation.
- The email branch has mutually exclusive accepted, explicit-failure, and timeout outcomes.
- The timeout is named but has no invented numeric value.
- The sequence iteration and Gherkin scenarios assert that failure and timeout both preserve Signup and result in no automatic retry.
- If the owner selects retry later, update this ADR and the Lab 4 iteration artifacts; do not silently change Lab 3.
