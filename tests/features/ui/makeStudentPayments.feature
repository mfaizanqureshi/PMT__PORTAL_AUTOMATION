# =============================================================================
# Make Student Payments — approved-payment coverage via the Student Emulator
# =============================================================================
# Each row opens the emulator for a different student, pays toward their payment
# plan, and asserts the payment is APPROVED (the counterpart to the decline
# suites in creditCardErrorHandling / elavonErrorHandling).
#
# Reuses the exact proven step sequence from those suites — only the final
# assertion differs ("I should see the payment approved").
#
# BEFORE THIS CAN PASS:
#   1. Fill the Examples table with your real students (studentId, institution,
#      the charge row to pay, amount, a SAVED payment method + option that
#      approves in the QA sandbox). Add one row per student, up to 50.
#   2. The approved success locator in CreditCardPage.verifyPaymentApproved()
#      is PROVISIONAL — confirm it from one real approved payment first.
#
# Run (PowerShell, from D:\):
#   node scripts/run-cucumber.js tests/features/ui/makeStudentPayments.feature --tags @smoke
# =============================================================================

@ui @makeStudentPayments @sharedSession
Feature: Make Student Payments
  A student opens the emulator, pays toward their payment plan, and the payment is approved.

  @smoke
  Scenario Outline: Student <studentId> makes an approved payment
    Given the student portal is open for student "<studentId>" with "<institutionType>" institution "<institutionName>"
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "<chargeLabel>"
    And I enter the amount "<amount>"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "<paymentMethod>"
    And I select the payment option "<paymentOption>"
    And I click on the Next button in the new tab
    And I click on the PAY NOW
    Then I should see the payment approved
    And I return to the Payment Center

    # Replace these placeholder rows with your real students (up to 50).
    # Keep @smoke on 2-3 rows for CI; move the rest to a second Examples block
    # (without @smoke) for the full on-demand run.
    Examples:
      | studentId | institutionType | institutionName                | chargeLabel                                       | amount | paymentMethod          | paymentOption |
      | 1000053   | Domestic        | Custom - Colleague - Interac   | Make a partial payment toward your payment plan   | 100.00 | REPLACE_PAYMENT_METHOD | REPLACE_OPTION |
      | REPLACE   | Domestic        | Custom - Colleague - Interac   | Make a partial payment toward your payment plan   | 100.00 | REPLACE_PAYMENT_METHOD | REPLACE_OPTION |
