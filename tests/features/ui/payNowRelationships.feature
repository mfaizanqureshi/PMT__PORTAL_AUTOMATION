# =============================================================================
# Pay Now - payer is SOMEONE ELSE (Parent / Family member / Friend / Other)
# =============================================================================
# Same flow as payNowMethods.feature up to Payer Information, then the "Someone else" path:
# relationship dropdown + two ID sections (student and payer). Lands on Student Information.
# Start small: Pakistan + first method. Widen the Examples once this passes.
#
# Run (PowerShell, from D:\, Node 18+):
#   $env:TEST_ENV='V2'; node scripts/run-cucumber.js tests/features/ui/payNowRelationships.feature
# =============================================================================
@ui @payNow @payNowRelationships
Feature: Pay Now - payer is someone else

  Background:
    Given I open the institute search page
    When I search for the institute "ottawa"
    And I select the institute "University of Ottawa"
    And I click on the Pay now button of the institute

  @smoke
  Scenario Outline: <country> - <relationship> pays with <method>
    When I click on the country dropdown
    And I select the country "<country>"
    And I enter a random pay now amount
    And I select the pay now method "<method>"
    When I click NEXT on the pay now page
    And I complete the payer information as someone else, a "<relationship>", for "<country>"
    Then I should be on the "Student Information" step
    When I complete the student information
    Then I should be on the "Confirm & Pay" step
    And the confirm and pay review shows my payment details
    When I click CONFIRM on the pay now review

    Examples:
      | country  | method                             | relationship  |
      | Pakistan | Bank Transfer in US Dollar (USD)   | Parent        |
      | Pakistan | Bank Transfer in US Dollar (USD)   | Family member |
      | Pakistan | Bank Transfer in US Dollar (USD)   | Friend        |
      | Pakistan | Bank Transfer in US Dollar (USD)   | Other         |
