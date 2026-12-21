# Needs before step code:
# - A student with a credit balance in Custom - Colleague - International
# - Is generating refunds / creating a settlement safe in QA?
@ui @regression @refunds @international @wip
@sharedSession
Feature: Refunds (International)
  International refunds are generated, settled, and shared by link.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - International" of type "International"
    And I open "Refunds" from the side menu

  @rfIntlGenerate @happy @destructive
  Scenario: Generate new refunds
    When I click "Generate New Refunds"
    And I add a refund for a student with a credit balance
    Then the refund should be listed in "Initiated Refunds"

  @rfIntlSettlement @happy @destructive
  Scenario: Create a settlement from initiated refunds
    Given an initiated refund from this run exists
    When I select that refund
    And I click "Create a Settlement" and confirm
    Then the settlement should be listed in "Batch Settlements"

  @rfIntlCopyLink @happy
  Scenario: Copy a processed refund link
    Given the "Processed Refunds" tab lists at least one refund
    When I copy the link of the first processed refund
    Then the copied link should open the refund details
    And the beneficiary country should be shown

  @rfIntlInvalidAmount @negative @added
  Scenario Outline: An invalid International refund amount is rejected
    When I click "Generate New Refunds"
    And I add a refund of "<amount>" for a student with a credit balance
    Then I should see a refund amount validation message

    Examples:
      | amount               |
      | 0.00                 |
      | more than the credit |
