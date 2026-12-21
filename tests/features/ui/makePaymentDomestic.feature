# =============================================================================
# Make Student Payment — Domestic (approved-payment check via the Student Emulator)
# =============================================================================
# Same proven step sequence as makeStudentPayments.feature, scoped to domestic institutions.
# Fill REPLACE_* values with a real student, a SAVED payment method and an option
# that approves in the QA sandbox. verifyPaymentApproved() locator is PROVISIONAL.
#
# Run (PowerShell, from D:\):
#   node scripts/run-cucumber.js tests/features/ui/makePaymentDomestic.feature --tags @smoke
# =============================================================================

@ui @makePaymentDomestic @sharedSession
Feature: Make Student Payment - Domestic
  A domestic student opens the emulator, pays toward their payment plan, and the payment is approved.

  @smoke @domestic
  Scenario Outline: Domestic student <studentId> makes an approved payment
    Given the student portal is open for student "<studentId>" with "<institutionType>" institution "<institutionName>"
    When I pay "<amount>" toward "<chargeLabel>" using method "<paymentMethod>" and option "<paymentOption>"
    And I click on the Next button in the new tab
    And I click on the PAY NOW
    Then the student payment is approved
    And I return to the Payment Center

    Examples:
      | studentId | institutionType | institutionName | chargeLabel | amount | paymentMethod | paymentOption |
      | 1000053 | Domestic | Custom - Colleague - Interac | Make a partial payment toward your payment plan | 100.00 | REPLACE_PAYMENT_METHOD | REPLACE_OPTION |
