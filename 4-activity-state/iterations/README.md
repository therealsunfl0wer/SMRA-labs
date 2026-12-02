# Lab 4 Iterations

These focused iterations refine the Lab 4 activity model without changing Labs 1-3.

- [Email delivery requirements delta](requirements-update.md) and [use-case delta](use-cases-update.md) specify Signup notification outcomes.
- [scenarios.feature](scenarios.feature) covers explicit email failure and no response by the `EMAIL_RESPONSE_TIMEOUT` parameter.
- [scenario-01-signup-email-failure.mmd](scenario-01-signup-email-failure.mmd) is the supporting sequence iteration for those outcomes.
- [ADR 001](../adr/001-signup-email-failure-policy.md) compares rollback, retry-then-keep, and keep-without-retry.

The primary process remains the single PlantUML activity diagram in the Lab 4 root. This sequence iteration is supporting evidence for the new email-failure behavior, not a second primary process notation.
