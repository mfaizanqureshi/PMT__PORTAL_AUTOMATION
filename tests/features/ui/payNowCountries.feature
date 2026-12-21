# =============================================================================
# Pay Now - payment options per paying country (V2 public page, no login)
# =============================================================================
# Flow: search University of Ottawa -> Pay now -> pick the country -> enter an amount.
# Expected option lists live in src/fixtures/payNowCountries.json (read from the live page).
# Converted amounts change with the FX rate, so only "> 0 and in the right currency" is checked.
#
# Run (PowerShell, from D:\, Node 18+):
#   $env:TEST_ENV='V2'; node scripts/run-cucumber.js tests/features/ui/payNowCountries.feature
# =============================================================================
@ui @payNow @payNowCountries
Feature: Pay Now - payment options by country

  Background:
    Given I open the institute search page
    When I search for the institute "ottawa"
    And I select the institute "University of Ottawa"
    And I click on the Pay now button of the institute

  @smoke
  Scenario Outline: <country> shows its payment options with converted amounts
    When I click on the country dropdown
    And I select the country "<country>"
    And I enter a random pay now amount
    Then the payment options for "<country>" match the expected list
    And every payment option shows an amount greater than 0 in its currency

    Examples:
      | country        |
      | Pakistan |
      | India |
      | United Kingdom |
      | United States |
      | China |
      | Singapore |
      | Canada |
      | Malaysia |
      | Philippines |
      | Vietnam |
