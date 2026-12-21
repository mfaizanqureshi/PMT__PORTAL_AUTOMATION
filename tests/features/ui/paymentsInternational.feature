# Needs before step code:
# - Custom - Colleague - International has settled batches in the default date range
@ui @regression @payments @international @wip
@sharedSession
Feature: Payments (International)
  International settled payments have extra sub-tabs for settlements,
  treasury, payment files and returns.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - International" of type "International"
    And I open "Payments" from the side menu

  @pmIntlSettledTabs @happy
  Scenario: View the International settled payment sub-tabs
    When I open the "Settled Payments" tab
    Then I should see the sub-tabs "Posted Batches, Settlements Details, Reconciliation Report, Treasury Report, Payment Files, Returns / Chargebacks"
    And each sub-tab should show its grid

  @pmIntlNoMatch @negative @added
  Scenario: Searching an unknown payment ID shows no records
    When I open the "Unfunded Payments" tab
    And I search payments for "NO-SUCH-PAYMENT"
    Then the grid should show no records

  @pmIntlTreasury @dataCheck @added
  Scenario: Treasury report totals match the settled batches
    When I open the "Settled Payments" tab
    And I open the "Treasury Report" sub-tab
    Then the funded-to-bank total should equal the sum of the settled batch amounts
