# UC-MUS-001 Use-Case Delta: Email Delivery Failure

This is a focused iteration of UC-MUS-001 for Lab 4. It does not modify the original Task 2 use-case catalog or Task 3 sequence artifacts.

## Additional success-path outcome

After the Signup is created, the system records one site Notification and one email Notification for the owning Band. These channel operations are independent. If Email Service accepts the email, the email Notification has status `sent`; if Email Service reports failure or does not respond before `EMAIL_RESPONSE_TIMEOUT`, it has status `failed`. In the failure case the Band is not guaranteed to have received the email; the record captures the failed channel outcome. The Signup remains created and the Musician receives the normal Signup confirmation in either email outcome.

Exactly one email Notification is recorded per Signup, with the final outcome. The site Notification is recorded in its own parallel branch. This failure outcome specializes the unconditional email-received postcondition in the original UC-MUS-001 for email failure only; the original Task 2 file remains unchanged.

## Retry policy

**ASSUMPTION:** No automatic retry is scheduled; the single delivery attempt results in the final email Notification status. This choice is based on the existing Lab 4 draft and is compared with alternatives in [ADR 001](../adr/001-signup-email-failure-policy.md).

`EMAIL_RESPONSE_TIMEOUT` is a parameter name, not a specified duration. A missing response by that deadline is treated as email failure.
