# Needs before step code:
# - Test user with "Cashiering & Student Manager" in Custom - Colleague - Interac (seen in menu)
# - Student 1000053, term 27S
# - Opening amount for the cashier session (cash count)
# - Supervisor rights for close/reconcile (same user or a second one?)
@ui @regression @cashiering @wip
@sharedSession
Feature: Cashiering session
  A cashier opens a session, takes a payment, closes the session,
  and a supervisor reconciles it.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "Cashiering & Student Manager" from the side menu

  @cashOpenSession @happy @destructive
  Scenario: Open a cashier session
    When I open a new cashier session
    Then the session should be shown as "Open"
    And the session summary should show zero transactions

  @cashTakePayment @happy @destructive
  Scenario: Take a cash payment in the open session
    Given a cashier session is open
    When I search for student "1000053"
    And I open the student's statement for term "27S"
    And I make a cash payment of "10.00" for an outstanding charge with a balance of at least "10.00"
    Then I should see the payment confirmation
    And the transaction should be listed in the session transactions

  @cashCloseSession @happy @destructive
  Scenario: Close the cashier session
    Given a cashier session is open with at least one transaction
    When I enter the cash count matching the session total
    And I close the cashier session
    Then the session should move to "Closed sessions"

  @cashReconcileSession @happy @destructive
  Scenario: Supervisor reconciles the closed session
    Given a closed cashier session exists
    When I open the closed session as a supervisor
    And I enter the supervisor cash count matching the session total
    And I reconcile the session
    Then the session should move to "Reconciled sessions"
