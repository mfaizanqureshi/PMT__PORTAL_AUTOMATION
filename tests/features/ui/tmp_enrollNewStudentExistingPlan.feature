# =============================================================================
# TEMPORARY / SCRATCH — delete when done
# =============================================================================
# A NEW student (1000055, no saved card) enrolls in the EXISTING Estimated plan
# "Test Payment Plan (Estimated PP)" (term "2027 Summer") and pays by Visa via
# the add-card flow. Mirrors the proven enrollEstimatedPaymentPlan flow, only the
# student differs.
#
# Run (PowerShell, from D:\):
#   $env:DEFAULT_TIMEOUT="90000"; $env:STEP_TIMEOUT="180000"; $env:HEADLESS="false"
#   node scripts/run-cucumber.js tests/features/ui/tmp_enrollNewStudentExistingPlan.feature --tags @tmp
# =============================================================================

@ui @studentportal @tmp @sharedSession
Feature: TEMP - New student enrolls in the existing Estimated plan and pays

  Scenario: New student 1000055 enrolls in the Estimated plan and completes an approved Visa payment
    Given the student portal is open for student "1000055" with "Domestic" institution "Custom - Colleague - Interac"
    When I click on the " ENROLL IN PAYMENT PLAN " button
    And I click on the dropdown and select the "2027 Summer"
    And I Verify the text of payment plan "Test Payment Plan (Estimated PP)"
    And I click on the select button
    And I click on the button Calculate
    # No installment checkbox needed - Setup Fee + Down Payment are the "due now" items
    # and are pre-selected, so NEXT is already enabled.
    And I click on the Next button in the new tab
    And I select the No radio button for "No, I do not want to set up automatic payments."
    # Selecting "No" auto-pops the "Are you sure?" confirmation; confirm it (YES). The Payment
    # Details (method selection) then appear inline on this same step - NO next in between.
    And I click on the "Yes" button of the conformation popup
    And I click dropdown for the "Select Payment Method"
    And I select the value "Visa (2.5% FEE)"
    # Selecting the method opens the "CREDIT CARD" add-card modal directly - no NEXT here.
    And I fill the card billing details
    And I enter the card details number "4242424242424242" expiry "12/2027" cvv "100"
    And I click on the ADD button to save the card
    And I select the payment option "QA Visa Test"
    And I click on the Next button in the new tab
    And I accept the plan agreement and sign
    And I click on the PAY NOW
    Then I should see the payment approved
