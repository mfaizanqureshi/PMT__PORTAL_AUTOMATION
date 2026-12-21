# Needs before step code:
# - A date range with NO cashier sessions in QA
# - The test exception (fixed ID in test data)
@ui @regression @reconciliation @wip
@sharedSession
Feature: Reconciliation Dashboard - filters and data checks
  Filters behave correctly and the numbers agree with each other.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "Reconciliation Dashboard" from the side menu

  @rcEmptyRange @negative
  Scenario: A date range with no sessions shows an empty state
    When I select a date range with no cashier sessions
    Then I should see an empty result with zero totals

  @rcBadRange @negative
  Scenario: End date before start date is not accepted
    When I set the end date before the start date
    Then I should see a date range validation message

  @rcTotalsMatch @dataCheck
  Scenario: Summary totals equal the sum of the listed sessions
    When I select a date range that has cashier sessions
    Then the summary totals should equal the sum of the listed sessions

  @rcReportMatches @dataCheck
  Scenario: A session report total equals its row total
    Given the "Cashier Sessions" tab lists sessions
    When I open the report of the first session
    Then the report total should equal that session's total in the list

  @rcExceptionInvalid @negative @added
  Scenario Outline: An exception cannot be saved with a bad session ID
    Given the "Exceptions" tab lists the test exception
    When I set the test exception's session ID to "<sessionId>"
    And I save the change
    Then I should see a session ID validation message

    Examples:
      | sessionId |
      |           |
      | 999999999 |
