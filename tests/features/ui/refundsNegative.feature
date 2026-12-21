# Needs before step code:
# - Credit balance of student 1000053
# - Confirm refund limit rule and error texts
@ui @regression @refunds @wip
@sharedSession
Feature: Refunds - validation and rules
  Refund amounts and batch actions follow the business rules.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "Refunds" from the side menu
    And I open the "Initiate Refunds" tab

  @rfOverCredit @negative
  Scenario: A refund above the student's credit is not accepted
    When I add a refund of more than the credit for student "1000053"
    Then I should see a refund amount validation message

  @rfZero @negative
  Scenario: A zero refund is not accepted
    When I add a refund of "0.00" for student "1000053"
    Then I should see a refund amount validation message

  @rfInvalidStudent @negative
  Scenario: An unknown student ID is not accepted
    When I search for student "9999999" to refund
    Then I should see that no student was found

  @rfNoBatchEmpty @negative
  Scenario: Cannot create a batch with no refund selected
    Then the "Create Interac Batch" button should be disabled

  @rfNoCancelBatched @negative
  Scenario: A refund already in a batch cannot be cancelled
    Given a refund batch from this run exists
    Then the cancel action should not be available for its refunds
