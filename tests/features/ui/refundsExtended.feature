# Needs before step code:
# - Returned / processed refunds in QA (Domestic lists are empty at the time of writing)
# - Fixed IDs of the test returned refund and test processed refund (each is used up once)
# - Is re-issuing as check or cancelling a processed refund safe in QA?
@ui @regression @refunds @wip
@sharedSession
Feature: Refunds - returns, processed refunds and filters (Domestic)
  Admin handles returned and processed refunds and filters the refund tabs.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "Refunds" from the side menu

  @rfReissueCheck @happy @destructive
  Scenario: Re-issue a returned refund as a check
    Given the "Returned Refunds" tab lists the test returned refund
    When I select the test returned refund
    And I click "Re-Issue as Check" and confirm
    Then I should see a success message for the re-issue

  @rfCancelProcessed @happy @destructive
  Scenario: Cancel a processed refund
    Given the "Processed Refunds" tab lists the test processed refund
    When I select the test processed refund
    And I click "Cancel Refund(s)" and confirm
    Then it should be listed in "Cancelled Refunds"

  @rfTabFilters @happy
  Scenario Outline: Filter a refunds tab by date range
    When I open the "<tab>" tab
    And I set the refunds date range to the last 90 days
    Then every listed refund should have a date in that range

    Examples:
      | tab               |
      | Interac Refunds   |
      | Credit Cards      |
      | Cancelled         |
