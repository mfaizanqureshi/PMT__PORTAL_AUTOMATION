# Needs before step code:
# - Closed cashier sessions in the last 6 months
# - Cashier templates created here are deleted at the end
@ui @regression @cashiering @wip
@sharedSession
Feature: Cashiering - history and templates
  Admin views past cashier sessions and manages cashier templates.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "Cashiering & Student Manager" from the side menu

  @cashHistory @happy
  Scenario: View cashiering history for a date range
    When I open the "Cashiering History" tab
    And I set the cashiering date range to the last 90 days
    Then I should see past sessions with their totals

  @cashTemplate @happy @destructive
  Scenario: Add a new cashier template
    When I open the "Configuration" tab
    And I add a new cashier template with a unique name
    Then the template should be listed
    And I delete the cashier template created by this run
