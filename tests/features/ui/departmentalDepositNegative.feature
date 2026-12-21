# BLOCKED: same as departmentalDeposit.feature (module not available for the test user).
# Behaviour from the frontend: Validate is disabled while the form is invalid (e.g. no
# description); with unequal totals Validate shows "Credit Amount is not equal to debit amount"
# (except Workday institutes, which have no equality check).
@ui @regression @departmentalDeposit @wip @blocked
@sharedSession
Feature: Departmental Deposit - validation
  A deposit cannot be made unless debit and credit are valid and balanced.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "Departmental Deposit/Transfer" from the side menu
    And I open the "Ledger" tab of departmental deposit

  @ddUnbalanced @negative
  Scenario: Debit and credit that do not match cannot be deposited
    When I click on the Add New Departmental Deposit button
    And I select the One Time Posting option
    And I add a debit row with amount "25"
    And I add a credit row with amount "20"
    And I enter the deposit description "Automation unbalanced deposit"
    And I click "Validate"
    Then I should see the message "Credit Amount is not equal to debit amount"
    And the "Make Deposit" button should be disabled

  @ddNoDescription @negative
  Scenario: A deposit without a description cannot be made
    When I click on the Add New Departmental Deposit button
    And I select the One Time Posting option
    And I add a debit row with amount "10"
    And I add a credit row with amount "10"
    Then the "Validate" button should be disabled

  @ddNoEditApproved @negative
  Scenario: An approved deposit cannot be edited
    Given an approved departmental deposit exists in the ledger
    Then its edit and approve actions should be disabled
