# BLOCKED: "Departmental Deposit/Transfer" is not in the side menu for the test user in
# Custom - Colleague - Interac. Needs: a test user with the claim view:departmental, and
# valid Non AR Codes in src/fixtures/departmentalDeposit.json.
@ui @regression @departmentalDeposit @wip @blocked
@sharedSession
Feature: Departmental Deposit
  Admin creates a one-time departmental deposit, validates it,
  and approves it in the ledger.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "Departmental Deposit/Transfer" from the side menu

  @ddOneTimePosting @happy @destructive
  Scenario: Make a one-time departmental deposit
    When I open the "Ledger" tab of departmental deposit
    And I click on the Add New Departmental Deposit button
    And I select the One Time Posting option
    And I add a debit row with amount "25"
    And I add a credit row with amount "25"
    And I enter the deposit description "Automation deposit"
    Then the Debit Amount and Credit Amount totals should both be "$25.00"
    When I validate and make the deposit
    Then I should see the deposit report with a Deposit ID
    When I close the deposit report
    Then the new deposit should be listed in the ledger

  @ddApprove @happy @destructive
  Scenario: Approve the new deposit in the ledger
    Given I open the "Ledger" tab of departmental deposit
    And a departmental deposit created by automation exists in the ledger
    When I click the approve action for that deposit
    And I click on the Yes button of popup
    Then the deposit status should be APPROVED with its actions disabled

  @ddSaveTemplate @happy @destructive
  Scenario: Save a one-time deposit as a template
    When I open the "Ledger" tab of departmental deposit
    And I click on the Add New Departmental Deposit button
    And I select the One Time Posting option
    And I add a debit row with amount "10"
    And I add a credit row with amount "10"
    And I enter the deposit description "Automation template deposit"
    And I tick Save as template with a unique template name
    And I validate and make the deposit
    Then I should see the deposit report with a Deposit ID
    When I close the deposit report
    And I open the "Template" tab of departmental deposit
    Then the new template should be listed
