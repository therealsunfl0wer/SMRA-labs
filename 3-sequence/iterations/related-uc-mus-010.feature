@related @UC-MUS-010
Feature: Cancel Signup

  Background:
    Given the Rent-a-Gig platform is running

  @P1 @cancellation
  Scenario: Musician cancels an existing Signup
    Given Musician 1 owns Signup 20 for Event 1
    And Event 1 is owned by Band 3
    And Email Service accepts outgoing messages
    When Musician 1 cancels Signup 20
    Then the Band that owns Event 1 should be notified by email and on the site
    And one email Notification and one site Notification should be recorded
    And Signup 20 should be deleted

  @P1 @cancellation @email-failure
  Scenario: Email delivery failure prevents Signup cancellation
    Given Musician 1 owns Signup 20 for Event 1
    And Event 1 is owned by Band 3
    And Email Service reports a delivery failure
    When Musician 1 cancels Signup 20
    Then the site Notification should remain recorded
    And an email Notification should be recorded with status "failed"
    And Signup 20 should remain active
    And the cancellation request should fail
    And no automatic email retry should be scheduled
