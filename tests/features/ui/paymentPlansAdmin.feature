# Needs before step code:
# - Never deactivate the plan used by paymentPlanMatrix.feature (term 27S)
# - Plans created here are deactivated at the end, since plans cannot be deleted
@ui @regression @paymentPlansAdmin @wip
@sharedSession
Feature: Payment Plans (admin)
  Admin manages payment plan configuration and views plan reports.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "Payment Plans" from the side menu

  @ppaAdd @happy @destructive
  Scenario: Add a new payment plan
    When I open the "Payment Plan Configuration" tab
    And I add a new payment plan with a unique name for term "27S"
    Then the new plan should be listed
    And I deactivate the plan created by this run

  @ppaToggle @happy
  Scenario: Deactivate and activate a payment plan
    Given a payment plan from this run exists
    When I switch the plan to inactive
    Then the plan should show as inactive
    When I switch the plan to active
    Then the plan should show as active

  @ppaRequired @negative
  Scenario: A plan without required fields cannot be saved
    When I open the "Payment Plan Configuration" tab
    And I click "Add New" and save without filling the form
    Then I should see required field messages

  @ppaActivityReport @happy
  Scenario: Filter the payment activity report by term code
    When I open the "Payment Activity" tab
    And I select the term code "27S"
    Then the activity report should show installment totals

  @ppaInstallmentReport @happy
  Scenario: Search installment details by student
    When I open the "Installment Details" tab
    And I search for student "1000053"
    Then the report should only show plans for student "1000053"

  @ppaEdit @happy @destructive @added
  Scenario: Edit a payment plan's description
    Given a payment plan from this run exists
    When I change the plan description to a unique text and save
    Then the plan should show the new description

  @ppaDuplicate @negative @added
  Scenario: A plan name that already exists is not accepted
    Given a payment plan from this run exists
    When I add a new payment plan with the same name for term "27S"
    Then I should see a duplicate plan name message

  @ppaInvalidValues @negative @added
  Scenario Outline: Invalid plan values are rejected
    When I open the "Payment Plan Configuration" tab
    And I add a new payment plan with "<problem>"
    Then I should see "<message>"

    Examples:
      | problem                       | message                         |
      | an end date before start date | a date range validation message |
      | a zero installment amount     | an amount validation message    |
      | a negative down payment       | an amount validation message    |

  @ppaSchedule @dataCheck @added
  Scenario: Installment schedule adds up to the plan total
    Given a payment plan from this run exists
    When I open the plan's installment schedule for student "1000053"
    Then the installments plus the down payment should equal the plan total
    And the installment dates should be in order within term "27S"
