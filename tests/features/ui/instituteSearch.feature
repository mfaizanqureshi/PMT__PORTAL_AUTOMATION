# Institute search autocomplete on the public page. URL = UI base URL of TEST_ENV (.env).
# Page is the V2 environment: run with TEST_ENV=V2.
# Run (PowerShell, from D:\, Node 18+):
#   node scripts/run-cucumber.js tests/features/ui/instituteSearch.feature
@ui @instituteSearch
Feature: Institute search

  @smoke
  Scenario: Search institute by name
    Given I open the institute search page
    When I search for the institute "ottawa"
    Then the institute results contain "ottawa"
    And I select the institute "University of Ottawa"
    And I click on the Pay now button of the institute
    And I click on the country dropdown
    Then the country list is shown
    And I select the country "Canada"
