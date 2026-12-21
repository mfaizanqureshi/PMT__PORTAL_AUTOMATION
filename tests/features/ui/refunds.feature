# Needs before step code:
# - Student 1000053 with a credit balance or a refundable payment
# - Is changing batch status safe in QA (it can send refunds onward)?
# - Refund method in use for this institution (Interac for Custom - Colleague - Interac)
@ui @regression @refunds @wip
@sharedSession
Feature: Refunds (Domestic)
  Admin initiates a refund for a student, adds it to an Interac batch,
  and moves the batch forward.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "Refunds" from the side menu

  @rfInitiate @happy @destructive
  Scenario: Initiate a refund for a student
    When I open the "Initiate Refunds" tab
    And I add a refund of "5.00" for student "1000053"
    Then the refund should be listed as initiated

  # This institution's batch button is "Create Interac Batch" (other institutions show
  # "Create Bank Transfers Batch") - one flow, so it is covered once here.
  @rfCreateBatch @happy @destructive
  Scenario: Create an Interac refund batch
    Given an initiated refund from this run exists
    When I select that refund
    And I click "Create Interac Batch" and confirm
    Then the batch should be listed in "Batch Settlements"

  @rfBatchStatus @happy @destructive
  Scenario: Move the refund batch to the next status
    Given a refund batch from this run exists
    When I change the batch status to the next step
    Then the batch should show the new status

  @rfCancel @happy @destructive
  Scenario: Cancel an initiated refund
    Given an initiated refund from this run exists
    When I cancel that refund
    Then it should be listed in "Cancelled Refunds"

  @rfMethods @happy @destructive @added
  Scenario Outline: Initiate a refund with each refund method
    When I open the "Initiate Refunds" tab
    And I add a refund of "1.00" for student "1000053" by "<method>"
    Then the refund should be listed as initiated with method "<method>"

    Examples:
      | method |
      | ACH    |
      | Cheque |
      | Card   |

  @rfSearchExport @happy @added
  Scenario: Search refunds by student and export
    When I open the "Processed Refunds" tab
    And I search refunds for student "1000053"
    Then every listed refund should belong to student "1000053"
    When I click "Export"
    Then a file should download

  @rfFullCredit @happy @destructive @added
  Scenario: A refund equal to the full credit is accepted
    When I open the "Initiate Refunds" tab
    And I add a refund of the full credit for student "1000053"
    Then the refund should be listed as initiated
