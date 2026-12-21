# =============================================================================
# Student term payments - one payment per student from the UNI portal Student Emulator
# =============================================================================
# For each student (Examples rows): UNI portal -> Service Center -> Student Emulator -> student ID
# -> emulator opens in a new tab -> ENROLL IN PAYMENT PLAN -> select the term -> a DIFFERENT random
# amount (range in .env: STUDENT_PAYMENT_MIN_AMOUNT / MAX) -> student details -> bank -> pay.
# Every student is written to test-data/studentPaymentRecords.csv (student ID, term, bank,
# amount, result) by the After hook, one line per attempt, never overwritten.
#
# STILL NEEDED before this can pass (marked TODO below):
#   1. The student IDs (Examples) and their institution / term / plan name.
#   2. "Click on the payment": ENROLL IN PAYMENT PLAN (assumed) or MAKE PAYMENT?
#   3. The exact "bank" payment method name and the student-details fields.
#
# Each run logs in to QA (OTP) - run only when ready:
#   node scripts/run-cucumber.js tests/features/ui/studentTermPayments.feature
# =============================================================================

@ui @studentportal @studentTermPayments @sharedSession @wip
Feature: Student term payments

  Scenario Outline: Student <studentId> pays for term <term> with <bank>
    Given I will record this payment for student "<studentId>", term "<term>" and bank "<bank>"
    And the student portal is open for student "<studentId>" with "<institutionType>" institution "<institutionName>"
    When I click on the " ENROLL IN PAYMENT PLAN " button
    And I click on the dropdown and select the "<term>"
    And I Verify the text of payment plan "<plan>"
    And I click on the select button
    And I enter a random estimated amount
    And I click on the button Calculate
    # TODO: student details fields (first name, last name, address ... ) - confirm which ones
    # TODO: select the bank: "<bank>" - confirm the exact payment method option name
    # TODO: pay and verify the approved result
    Then I should see the payment approved

    # TODO: replace with the real student IDs. 1000054 is only the student used in the
    # existing enroll feature, to show the shape.
    Examples:
      | studentId | institutionType | institutionName              | term        | plan                             | bank         |
      | 1000054   | Domestic        | Custom - Colleague - Interac | 2027 Summer | Test Payment Plan (Estimated PP) | REPLACE_BANK |
