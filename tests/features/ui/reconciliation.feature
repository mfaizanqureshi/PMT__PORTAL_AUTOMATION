# Needs before step code:
# - A date range in QA that has reconciled cashier sessions (the default last 90 days has them)
# - Is editing an exception's session ID allowed in QA?
# - The test exception (fixed ID in test data); its session ID is restored at the end
@ui @regression @reconciliation @wip
@sharedSession
Feature: Reconciliation Dashboard
  Admin reviews cashier session reconciliation and handles exceptions.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "Reconciliation Dashboard" from the side menu

  @rcSummary @happy
  Scenario: View the reconciliation summary
    When I select a date range that has cashier sessions
    Then I should see the reconciliation summary totals
    And the "Cashier Sessions" tab should list sessions

  @rcReport @happy
  Scenario: Open a session's reconciliation report
    Given the "Cashier Sessions" tab lists sessions
    When I open the report of the first session
    Then I should see its payment categories and totals

  @rcSessionLink @happy
  Scenario: Open a session from its Session ID link
    Given the "Cashier Sessions" tab lists sessions
    When I click the Session ID of the first session
    Then I should see that session's report

  @rcFunded @happy
  Scenario: View funded cashier sessions
    When I open the "Funded Sessions" tab
    Then I should see funded sessions with their funded dates

  @rcException @happy @destructive
  Scenario: Update an exception's session
    Given the "Exceptions" tab lists the test exception
    And I note the test exception's original session ID
    When I edit the session ID of the test exception
    And I save the change
    Then the exception should show the new session ID
    And I restore the exception's original session ID

  @rcExport @happy @added
  Scenario Outline: Export a reconciliation tab
    When I open the "<tab>" tab
    And I click "Export"
    Then a file should download

    Examples:
      | tab              |
      | Cashier Sessions |
      | Funded Sessions  |
      | Exceptions       |
