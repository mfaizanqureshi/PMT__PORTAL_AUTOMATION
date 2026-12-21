# Needs before step code:
# - Unfunded and received payments for test student 1000053 in the selected date range
# - @destructive scenarios (mark, cancel, post) cannot be undone - confirm they are safe in QA
@ui @regression @payments @wip
@sharedSession
Feature: Payments (Domestic)
  Admin reviews unfunded, unreconciled, received and settled payments
  and moves payments between these states.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "Payments" from the side menu

  @pmSearch @happy
  Scenario: Search unfunded payments by student ID
    When I open the "Unfunded Payments" tab
    And I search payments for student "1000053"
    Then every listed payment should belong to student "1000053"

  @pmSearchPaymentId @happy
  Scenario: Search unfunded payments by payment ID
    Given the "Unfunded Payments" tab lists at least one payment
    When I search payments for the payment ID of the first row
    Then only that payment should be listed

  @pmDateFilter @happy
  Scenario: Filter unfunded payments by date range
    When I open the "Unfunded Payments" tab
    And I set the payments date range to the last 30 days
    Then every listed payment should have a posted date in that range

  @pmMarkReceived @happy @destructive
  Scenario: Mark an unfunded payment of the test student as received
    Given an unfunded payment of student "1000053" exists
    When I select that payment
    And I click "Mark Received" and confirm
    Then that payment should be listed in "Received Payments"

  @pmMarkCancelled @happy @destructive
  Scenario: Mark an unfunded payment of the test student as cancelled
    Given an unfunded payment of student "1000053" exists
    When I select that payment
    And I click "Mark Cancelled" and confirm
    Then that payment should no longer be listed in "Unfunded Payments"

  @pmPostUnreconciled @happy @destructive
  Scenario: Post an unreconciled transaction of the test student
    Given an unreconciled payment of student "1000053" exists
    When I select that payment
    And I click "Post Transactions" and confirm
    Then I should see a success message for the posting

  @pmPostingBatch @happy @destructive
  Scenario: Create a posting batch from a received payment
    Given a received payment of student "1000053" exists
    When I select that payment
    And I click "Create Posting Batch" and confirm
    Then a new posting batch should be listed

  @pmMarkUnfunded @happy @destructive
  Scenario: Mark a received payment back to unfunded
    Given a received payment of student "1000053" exists
    When I select that payment
    And I click "Mark Unfunded" and confirm
    Then that payment should be listed in "Unfunded Payments"

  @pmSettledDetails @happy
  Scenario: Open a settled batch's details
    When I open the "Settled Payments" tab
    And I open the first settled batch
    Then I should see the payments inside that batch

  @pmExport @happy
  Scenario Outline: Export a payments tab
    When I open the "<tab>" tab
    And I click "Export"
    Then a file should download

    Examples:
      | tab                   |
      | Unfunded Payments     |
      | Received Payments     |
      | Settled Payments      |

  @pmTabTotals @dataCheck
  Scenario: Tab header count and amount match the grid
    When I open the "Unfunded Payments" tab
    Then the count in the tab header should equal the number of payments in the grid
    And the amount in the tab header should equal the sum of the grid amounts

  @pmMarkNoSelection @negative
  Scenario: Mark Received with no payment selected is blocked
    When I open the "Unfunded Payments" tab
    Then the "Mark Received" button should be disabled

  @pmEmptyRange @negative
  Scenario: A date range with no payments shows an empty grid
    When I open the "Unfunded Payments" tab
    And I set a payments date range with no payments
    Then the grid should show no records

  @pmTabSearch @happy @added
  Scenario Outline: Search a payments tab by student ID
    When I open the "<tab>" tab
    And I search payments for student "1000053"
    Then every listed payment should belong to student "1000053"

    Examples:
      | tab                   |
      | Unreconciled Payments |
      | Received Payments     |

  @pmSettledFilter @happy @added
  Scenario: Filter settled batches by date range
    When I open the "Settled Payments" tab
    And I set the payments date range to the last 90 days
    Then every listed batch should have a creation date in that range

  @pmDeclineConfirm @negative @added
  Scenario Outline: Declining the confirmation keeps the payment unchanged
    Given an unfunded payment of student "1000053" exists
    When I select that payment
    And I click "<action>" and decline the confirmation
    Then that payment should still be listed in "Unfunded Payments"

    Examples:
      | action         |
      | Mark Received  |
      | Mark Cancelled |
