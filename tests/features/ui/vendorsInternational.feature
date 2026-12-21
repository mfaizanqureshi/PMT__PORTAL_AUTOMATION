# Needs before step code:
# - Safe beneficiary details with a non-CAD/USD settlement currency for QA
@ui @regression @vendors @international @wip
@sharedSession
Feature: Vendors (International)
  International beneficiaries carry a settlement currency.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - International" of type "International"
    And I open "Vendors" from the side menu

  @vnIntlRequest @happy @destructive @added
  Scenario: Create an International beneficiary request with a settlement currency
    When I open the "Request Beneficiary Instructions" tab
    And I request beneficiary instructions with a unique name and settlement currency "EUR"
    Then the request should be listed with status "Initiated"

  @vnIntlAuthorized @happy @added
  Scenario: Authorized International beneficiaries show their settlement currency
    When I open the "Authorized Beneficiaries" tab
    Then every listed beneficiary should show a settlement currency
