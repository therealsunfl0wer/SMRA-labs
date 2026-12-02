@rent-a-gig @UC-MUS-001 @lab4-email-policy
Feature: Signup notifications when email delivery fails

  Background:
    Given the Rent-a-Gig platform is running

  @P1 @signup @email-failure
  Scenario: Email delivery failure does not roll back a Signup
    Given Musician 1 exists
    And published Event 1 exists with capacity remaining
    And no Signup exists for Musician 1 and Event 1
    And Email Service reports a delivery failure
    When Musician 1 signs up for Event 1
    Then one Signup should be created for Musician 1 and Event 1
    And exactly one email Notification should be recorded with status "failed"
    And exactly one site Notification should be recorded
    And the Musician should receive Signup confirmation
    And no automatic email retry should be scheduled

  @P1 @signup @email-timeout @retry-policy
  Scenario: Missing email response is treated as failure without retry
    Given Musician 2 exists
    And published Event 2 exists with capacity remaining
    And no Signup exists for Musician 2 and Event 2
    And Email Service does not respond before EMAIL_RESPONSE_TIMEOUT
    When Musician 2 signs up for Event 2
    Then one Signup should be created for Musician 2 and Event 2
    And exactly one email Notification should be recorded with status "failed"
    And exactly one site Notification should be recorded
    And the Musician should receive Signup confirmation
    And no automatic email retry should be scheduled
