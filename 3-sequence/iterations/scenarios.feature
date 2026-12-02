@rent-a-gig @UC-MUS-001
Feature: Sign Up for Event

  Background:
    Given the Rent-a-Gig platform is running

  @P1 @signup @success
  Scenario: Musician signs up successfully
    Given Musician 1 exists
    And published Event 1 exists with capacity 5
    And Event 1 is owned by Band 3
    And no Signup exists for Musician 1 and Event 1
    And Event 1 has 4 Signups
    When Musician 1 signs up for Event 1 with info "Available"
    Then one Signup should be created for Musician 1 and Event 1
    And Band 3 should receive an email Notification
    And Band 3 should receive a site Notification
    And exactly one Notification per channel should be recorded

  @P1 @signup @duplicate
  Scenario: Duplicate Signup is rejected
    Given Musician 1 exists
    And published Event 1 exists
    And a Signup already exists for Musician 1 and Event 1
    When Musician 1 attempts to sign up for Event 1 again
    Then the system should reject with "Already signed up for this event"
    And no additional Signup should be created
    And no additional Notification should be recorded

  @P1 @signup @capacity
  Scenario: Signup is rejected when Event capacity is reached
    Given Musician 1 exists
    And published Event 1 exists with capacity 5
    And Event 1 has 5 Signups
    When Musician 1 attempts to sign up for Event 1
    Then the system should reject with "Event full"
    And no Signup should be created
    And no Band Notification should be recorded

  @P1 @signup @concurrency
  Scenario: Concurrent signups cannot exceed Event capacity
    Given published Event 1 exists with capacity 5
    And Event 1 has 4 Signups
    And Musician 1 and Musician 2 have no Signup for Event 1
    When both Musicians submit a Signup request at the same time
    Then exactly one Signup should be created
    And the other request should be rejected with "Event full"
    And Event 1 should have exactly 5 Signups
    And the Band should be notified for the created Signup only
