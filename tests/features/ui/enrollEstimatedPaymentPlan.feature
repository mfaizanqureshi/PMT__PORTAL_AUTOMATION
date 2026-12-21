# =============================================================================
# Enroll in an Estimated payment plan and pay by card
# =============================================================================
# A student with NO saved card enrolls in the Estimated payment plan via the
# Student Emulator, adds a new Visa card (billing + masked card fields), signs
# the agreement, and completes an APPROVED payment.
#
# Proven end-to-end on QA (student 1000054, term "2027 Summer",
# "Test Payment Plan (Estimated PP)", Visa) → "Transaction created successfully".
#
# Notes on the flow (why the steps are ordered this way):
#   * The student has no saved card, so picking a card method opens an
#     "Add Payment Method" form — billing renders first, then the card fields.
#   * The card fields are kendo-MASKED: they are TYPED, and the expiry needs the
#     full 4-digit year WITH the slash ("12/2027"), or ADD never enables.
#   * After ADD the card becomes a selectable option ("QA Visa Test"); selecting
#     it leads to the agreement + e-signature before PAY NOW.
#
# This flow is slow on the QA cold cache (the confirm popup and the add-card
# transition can each take ~45s), so run with raised timeouts, e.g.:
#   $env:DEFAULT_TIMEOUT="90000"; $env:STEP_TIMEOUT="180000"
#
# Run (PowerShell, from D:\):
#   node scripts/run-cucumber.js tests/features/ui/enrollEstimatedPaymentPlan.feature --tags @estimatedPlan
# =============================================================================

@ui @studentportal @estimatedPlan @sharedSession
Feature: Enroll in an Estimated payment plan and pay by card
  A student enrolls in the Estimated payment plan, adds a new Visa card, signs the
  agreement, and the payment is approved.

  @approved
  Scenario: Student enrolls in the Estimated plan and completes an approved Visa payment
    Given the student portal is open for student "1000054" with "Domestic" institution "Custom - Colleague - Interac"
    When I click on the " ENROLL IN PAYMENT PLAN " button
    And I click on the dropdown and select the "2027 Summer"
    And I Verify the text of payment plan "Test Payment Plan (Estimated PP)"
    And I click on the select button
    And I click on the button Calculate
    And I check the checkbox of the Installment 1
    And I click on the Next button in the new tab
    And I select the No radio button for "No, I do not want to set up automatic payments."
    And I click on the Next button in the new tab
    And I click on the "Yes" button of the conformation popup
    And I click dropdown for the "Select Payment Method"
    And I select the value "Visa (2.5% FEE)"
    And I click on the Next button in the new tab
    And I fill the card billing details
    And I enter the card details number "4242424242424242" expiry "12/2027" cvv "100"
    And I click on the ADD button to save the card
    And I select the payment option "QA Visa Test"
    And I click on the Next button in the new tab
    And I accept the plan agreement and sign
    And I click on the PAY NOW
    Then I should see the payment approved
