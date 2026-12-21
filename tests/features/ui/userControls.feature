# Needs before step code:
# - Email domain allowed for test users (new user gets an invite email?)
# - Never deactivate the automation user itself
@ui @regression @userControls @wip
@sharedSession
Feature: User Controls
  Admin adds, finds and deactivates portal users, and edits their own profile.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "User Controls" from the side menu

  @ucAddUser @happy @destructive
  Scenario: Add a new user
    When I open the "User Access" tab
    And I add a new user with a unique email
    Then the new user should be listed as active
    And I deactivate the user created by this run

  @ucToggleUser @happy
  Scenario: Deactivate and activate a user
    Given a user from this run exists
    When I switch that user to inactive
    Then the user should show as inactive
    When I switch that user to active
    Then the user should show as active

  @ucSearch @happy
  Scenario: Search users
    When I open the "User Access" tab
    And I search users for the automation user's email
    Then only that user should be listed

  @ucRequired @negative
  Scenario Outline: Adding an invalid user is rejected
    When I open the "User Access" tab
    And I add a new user with "<problem>"
    Then I should see "<message>"

    Examples:
      | problem              | message                  |
      | no email             | a required field message |
      | an existing email    | a duplicate user message |

  # Smoke check of the save call only (saves current values back).
  @ucProfile @happy
  Scenario: Edit own profile
    When I open the "Manage Profile" tab
    And I save my profile with its current values
    Then I should see a success message for the profile

  @ucEditUser @happy @destructive @added
  Scenario: Edit a user's name
    Given a user from this run exists
    When I change that user's first name and save
    Then the user should be listed with the new first name

  @ucAssignClaim @security @destructive @added
  Scenario: A permission given to a user opens only the matching module
    Given a user from this run exists
    When I give that user only the "Reconciliation Dashboard" permission
    And I log in as that user
    Then the side menu should include "Reconciliation Dashboard"
    And the side menu should not include "Refunds"

  @ucInvalidEmail @negative @added
  Scenario: A user with an invalid email format is rejected
    When I open the "User Access" tab
    And I add a new user with the email "not-an-email"
    Then I should see an email validation message
