# Needs before step code:
# - Confirm max payment rule (can a payment exceed the outstanding charge?)
# - Student 1000053 needs an outstanding charge in 27S with at least 5.00 left
@ui @regression @makePayment @wip
@sharedSession
Feature: Make Payment - validation and balance check
  Payment amounts are validated, and a payment lowers the student balance.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "Cashiering & Student Manager" from the side menu
    And a cashier session is open
    And I search for student "1000053"
    And I open the student's statement for term "27S"
    And I click "Make Payment"

  @mpZeroAmount @negative
  Scenario: A zero amount is not accepted
    When I select an outstanding charge with a balance of at least "5.00"
    And I change its payment amount to "0.00"
    Then I should not be able to go to the next step

  @mpOverAmount @negative
  Scenario: An amount above the charge balance is not accepted
    When I select an outstanding charge with a balance of at least "5.00"
    And I change its payment amount to more than its balance
    Then I should see an amount validation message

  @mpInvalidAmount @negative
  Scenario Outline: Invalid amount text is rejected
    When I select an outstanding charge with a balance of at least "5.00"
    And I change its payment amount to "<amount>"
    Then I should see an amount validation message

    Examples:
      | amount |
      | -5     |
      | abc    |
      | 1.234  |

  @mpNoChargeSelected @negative
  Scenario: Cannot continue with no charge selected
    Then I should not be able to go to the next step

  @mpBalanceDrops @dataCheck @destructive
  Scenario: The student balance goes down after payment
    Given I note the student's balance for term "27S"
    When I pay "5.00" in cash for an outstanding charge with a balance of at least "5.00"
    Then the student's balance for term "27S" should be "5.00" lower

  @mpReceiptBadEmail @negative @destructive @added
  Scenario: Emailing the receipt to an invalid address is rejected
    When I pay "1.00" in cash for an outstanding charge with a balance of at least "5.00"
    And I send the receipt to "not-an-email"
    Then I should see an email validation message

  @mpChequeInvalid @negative @added
  Scenario: A cheque payment with missing cheque details is blocked
    When I select an outstanding charge with a balance of at least "5.00"
    And I change its payment amount to "1.00"
    And I go to the next step
    And I select the payment method "Cheque" without entering the cheque details
    Then I should not be able to go to the next step
