# Needs before step code:
# - Open cashier session (Make Payment is reached from a student statement in Cashiering)
# - Student 1000053 with an outstanding charge in term 27S
# - Allowed payment methods for this institution (cash / cheque / card) and test cheque details
# - Email address that may receive receipts in QA
@ui @regression @makePayment @wip
@sharedSession
Feature: Make Payment
  A cashier takes a payment for a student's outstanding charges
  and gives the student a receipt.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "Cashiering & Student Manager" from the side menu
    And a cashier session is open

  @mpCash @happy @destructive
  Scenario: Pay part of an outstanding charge in cash
    Given I search for student "1000053"
    And I open the student's statement for term "27S"
    When I click "Make Payment"
    And I select an outstanding charge with a balance of at least "5.00"
    And I change its payment amount to "5.00"
    And I go to the next step
    And I select the payment method "Cash"
    And I go to the next step
    Then I should see the payment confirmation for "5.00"
    And the receipt PDF should download

  @mpCheque @happy @destructive
  Scenario: Pay with a cheque
    Given I search for student "1000053"
    And I open the student's statement for term "27S"
    When I click "Make Payment"
    And I select an outstanding charge with a balance of at least "5.00"
    And I change its payment amount to "5.00"
    And I go to the next step
    And I select the payment method "Cheque" and enter the cheque details
    And I go to the next step
    Then I should see the payment confirmation for "5.00"

  @mpEmailReceipt @happy @destructive
  Scenario: Email the receipt after payment
    Given I have just completed a payment for student "1000053"
    When I send the receipt by email
    Then I should see a success message for the email

  @mpRemoveItem @happy
  Scenario: Remove an item before paying
    Given I search for student "1000053"
    And I open the student's statement for term "27S"
    When I click "Make Payment"
    And I select two outstanding charges
    And I remove the second charge
    Then only one charge should remain in the payment
    And the payment total should match that charge

  @mpCard @happy @destructive @added
  Scenario: Pay with a card
    Given I search for student "1000053"
    And I open the student's statement for term "27S"
    When I click "Make Payment"
    And I select an outstanding charge with a balance of at least "5.00"
    And I change its payment amount to "5.00"
    And I go to the next step
    And I select the payment method "Card" and enter the test card details
    And I go to the next step
    Then I should see the payment confirmation for "5.00"

  @mpSeveralCharges @happy @destructive @added
  Scenario: Pay several charges at once
    Given I search for student "1000053"
    And I open the student's statement for term "27S"
    When I click "Make Payment"
    And I select two outstanding charges with "1.00" each
    And I pay in cash
    Then I should see the payment confirmation for "2.00"
    And both charges should show "1.00" paid

  @mpReceiptContent @dataCheck @destructive @added
  Scenario: The receipt shows the right payment details
    Given I have just completed a payment for student "1000053"
    When I open the receipt
    Then the receipt should show the student ID, payment ID, amount, method and date of that payment

  # BLOCKED: no void action was found in the cashiering code. Confirm with the developers; remove if it does not exist.
  @mpVoid @happy @destructive @added @blocked
  Scenario: Void a transaction in the open session
    Given I have just completed a payment for student "1000053"
    When I void that transaction
    Then the transaction should show as voided
    And the session total should not include it
