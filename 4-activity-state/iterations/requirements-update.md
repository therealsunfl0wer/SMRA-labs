# Signup Email Notification Requirements Delta

This focused Lab 4 iteration adds email-delivery outcomes to the existing Signup requirements. The original Task 2 and Task 3 files are unchanged.

## Requirements

- **LAB4-EV-001:** When Signup creation succeeds, the system shall record exactly one email Notification for that Signup, with its final delivery status.
- **LAB4-EV-002:** When Email Service accepts delivery, the system shall record the email Notification with status `sent`.
- **LAB4-IF-001:** If Email Service reports failure or provides no response before `EMAIL_RESPONSE_TIMEOUT`, the system shall record the email Notification with status `failed` and shall not roll back the Signup.
- **LAB4-EV-003:** The system shall record exactly one site Notification independently of the email branch.
- **LAB4-EV-004 (ASSUMPTION):** The system shall make one email delivery attempt and shall not automatically retry. This retains the current Lab 4 draft's policy and is evaluated in [ADR 001](../adr/001-signup-email-failure-policy.md).

`EMAIL_RESPONSE_TIMEOUT` is a named parameter only; no numeric value is specified. These requirements do not define failures while persisting Notification records or failures in non-email inter-layer requests.

## Relationship to prior requirements

Task 2 EARS-EV-008 requires email and site notifications when a Signup is created, with one Notification per channel. Task 3 scenarios describe the successful email path only. This delta adds explicit failure/no-response outcomes while preserving the Signup and the independent site Notification. On failure, the email Notification records an unsuccessful delivery; it does not assert that the Band received the email.
