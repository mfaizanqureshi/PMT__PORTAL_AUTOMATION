# Same institution as taxForms1098T.feature (Banner 9.3 - International).
@ui @regression @taxForms @international @wip
@sharedSession
Feature: Tax Forms (1098-T) - validation
  The 1098-T form rejects missing or invalid data.

  Background:
    Given the session is ready
    And I select the institution "Banner 9.3 - International" of type "International"
    And I open "Tax Forms" from the side menu

  @txRequired @negative
  Scenario: A form without required fields cannot be saved
    When I click "Add New"
    And I save the form without filling it
    Then I should see required field messages

  @txNoResults @negative
  Scenario: Search with no match shows an empty result
    When I select the tax year "2026"
    And I search for student "9999999"
    Then the grid should show no records
