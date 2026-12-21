# Needs before step code:
# - Confirm the error texts shown by the app for each rule below
# The no-session text comes from the frontend (ModulePermission.ModuleCashiering.NoActiveOrOpen).
@ui @regression @cashiering @wip
@sharedSession
Feature: Cashiering session - validation and rules
  The cashier session blocks actions that break its open/close/reconcile rules.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "Cashiering & Student Manager" from the side menu

  @cashNoSecondSession @negative
  Scenario: Cannot open a second session while one is open
    Given a cashier session is open
    When I try to open a new cashier session
    Then I should see an error that a session is already open

  @cashNoPaymentWhenClosed @negative
  Scenario: Without an open session the cashier is asked to open one
    Given no cashier session is open
    Then I should see the message "There are no active or open cashiering sessions under your profile, please open a cashiering session by clicking below."
    And I should see the button "Begin New Session"
    And the student statement should not be available

  @cashCountMismatch @negative @destructive
  Scenario: Closing with a wrong cash count shows the difference
    Given a cashier session is open with at least one transaction
    When I enter a cash count "1.00" less than the session total
    And I close the cashier session
    Then I should see the over/short difference of "-1.00"

  @cashNoReconcileOpen @negative
  Scenario: An open session cannot be reconciled
    Given a cashier session is open
    Then the reconcile action should not be available for that session

  @cashTotalsMatch @dataCheck
  Scenario: Session total equals the sum of its transactions
    Given a cashier session is open with at least one transaction
    Then the session total should equal the sum of the listed transactions
