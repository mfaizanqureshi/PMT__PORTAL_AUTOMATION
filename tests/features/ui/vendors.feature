# Needs before step code:
# - Beneficiary data for a request (name, email, currency) that is safe to use in QA
# - Does a request send an email to the beneficiary? (requests cannot be deleted - use a test email)
@ui @regression @vendors @wip
@sharedSession
Feature: Vendors (beneficiaries)
  Admin requests beneficiary instructions and views authorized beneficiaries.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "Vendors" from the side menu

  @vnRequest @happy @destructive
  Scenario: Create a beneficiary instruction request
    When I open the "Request Beneficiary Instructions" tab
    And I request beneficiary instructions with a unique beneficiary name
    Then the request should be listed with status "Initiated"

  @vnCopyReinitiate @happy @destructive
  Scenario: Copy the request link and re-initiate the request
    Given a beneficiary request from this run exists
    When I copy its link
    Then the copied link should not be empty
    When I re-initiate the request
    Then the contact attempts should go up by 1

  @vnSearchAuthorized @happy
  Scenario: Search authorized beneficiaries
    When I open the "Authorized Beneficiaries" tab
    And I search beneficiaries for "a"
    Then every listed beneficiary name should contain "a"

  @vnRequired @negative
  Scenario: A request without required fields is blocked
    When I open the "Request Beneficiary Instructions" tab
    And I submit a beneficiary request without filling it
    Then I should see required field messages

  @vnInvalidFields @negative @added
  Scenario Outline: A request with an invalid field is rejected
    When I open the "Request Beneficiary Instructions" tab
    And I request beneficiary instructions with "<problem>"
    Then I should see "<message>"

    Examples:
      | problem              | message                     |
      | an invalid email     | an email validation message |
      | no currency selected | a required field message    |

  @vnDuplicate @negative @added
  Scenario: A duplicate beneficiary request is not accepted
    Given a beneficiary request from this run exists
    When I request beneficiary instructions with the same beneficiary name
    Then I should see a duplicate request message

  @vnExport @happy @added
  Scenario Outline: Export a vendors tab
    When I open the "<tab>" tab
    And I click "Export"
    Then a file should download

    Examples:
      | tab                              |
      | Request Beneficiary Instructions |
      | Authorized Beneficiaries         |
