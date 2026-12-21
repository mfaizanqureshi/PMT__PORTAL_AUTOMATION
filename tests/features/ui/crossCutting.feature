# Needs before step code:
# - Expected menu per institution (from the portal exploration on 2026-11-03)
# The menu comes from the user's claims for the institute; Contact Support is always shown.
# Sponsor Center and KPI Dashboard open external pages.
@ui @regression @crossCutting @wip
@sharedSession
Feature: Institution switch, menu and language
  The header institution switch changes the data and menu shown.

  Background:
    Given the session is ready

  @xcSwitch @happy
  Scenario: Switch institution type and institution
    When I select the institution "Custom - Colleague - Interac" of type "Domestic"
    Then the header should show "Custom - Colleague - Interac"
    When I select the institution "Custom - Colleague - International" of type "International"
    Then the header should show "Custom - Colleague - International"

  @xcMenu @dataCheck
  Scenario Outline: The side menu shows the modules for the institution
    When I select the institution "<institution>" of type "<type>"
    Then the side menu should include "<module>"

    Examples:
      | institution                  | type          | module                       |
      | Custom - Colleague - Interac | Domestic      | Cashiering & Student Manager |
      | Custom - Colleague - Interac | Domestic      | MessageHub                   |
      | Banner 9.3 - International   | International | Tax Forms                    |
      | Custom - Colleague - Interac | Domestic      | Contact Support              |

  # There is no language switch in the admin header: labels follow the institute language.
  @xcFrench @happy
  Scenario: A French institution shows French labels
    When I select the institution "Peoplesoft - International" of type "International"
    Then the side menu should include "Paiements"
    And the side menu should include "Remboursements"

  @xcPagination @happy @added
  Scenario: Grid pagination moves through all rows
    Given I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "Payments" from the side menu
    When I open the "Settled Payments" tab
    And I go to the next grid page
    Then the rows should differ from the first page
    And the number of pages should match the "Total:" count and the page size

  @xcExportContents @dataCheck @added
  Scenario: An exported file has the same rows as the grid
    Given I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "Payments" from the side menu
    When I open the "Unfunded Payments" tab
    And I click "Export"
    Then the downloaded file should have as many rows as the grid "Total:"
    And its payment IDs should match the grid

  @xcLanguageBack @happy @added
  Scenario: Labels go back to English for an English institution
    Given I select the institution "Peoplesoft - International" of type "International"
    When I select the institution "Custom - Colleague - Interac" of type "Domestic"
    Then the side menu should include "Payments"
    And the side menu should not include "Paiements"
