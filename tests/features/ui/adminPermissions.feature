# Needs before step code:
# - A second test user with limited claims (TEST_LIMITED_USERNAME / PASSWORD in .env):
#   no Cashiering, Refunds, Configuration or User Controls access
# The frontend claims guard sends a user without the claim to /page-not-found.
@ui @regression @permissions @wip
Feature: Admin permissions
  A user without a module's claim neither sees the module nor can open it by URL.

  Background:
    Given I am logged in as the user without cashiering permission
    And I select the institution "Custom - Colleague - Interac" of type "Domestic"

  @permCashiering @security
  Scenario: A user without the cashiering claim cannot see the module
    Then the side menu should not include "Cashiering & Student Manager"

  @permMenus @security @added
  Scenario Outline: A limited user does not see modules outside their claims
    Then the side menu should not include "<module>"

    Examples:
      | module          |
      | Refunds         |
      | Configuration   |
      | User Controls   |

  @permDirectUrl @security @added
  Scenario Outline: A limited user cannot open a module by URL
    When I open the admin URL "<path>" directly
    Then I should be sent to the "page-not-found" page

    Examples:
      | path              |
      | /cashiering       |
      | /configuration    |
      | /user_controls    |
