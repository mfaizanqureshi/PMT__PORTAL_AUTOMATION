

@ui @tmp @createEstimatedEnroll @sharedSession
Feature: TEMP - Create an Estimated plan and enroll a new student

  Scenario: Admin creates the Estimated plan, then a new student enrolls and pays
    Given the session is ready

    # ---- PART 1: Admin creates the Estimated payment plan (PPM04) ----
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_04" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the None radio button for the Setup fee amount:
    And I select the None radio button for the Returned payments:
    And I click on the Next button

    And I verify the text "Estimated Payment Plan"
    And I select the Yes radio button of estimatedpaymentplan
    And I enter the Estimated Plan Min Amount 500
    And I enter the Estimated Plan Max Amount 5000
    And I select the estimated plan release calander from the plan data

    And I verify the text "Payment Plan Charges*"
    And I Enter the text "Automation Plan Charges"
    And I click on the "Select Details Code(s) or Category Code"
    And After that Righ side panel should be displayed
    And I click on the Search box and Search for code "CRSFE"
    And I click on the checkbox to select the add courses
    And I click on the right add button 4 time to add all the four codes to the left side
    Then select the first and second value
    Then click on the add button
    And I click on the save button
    Then I verify the code "CRSFE" is saved
    And I click on the Next button

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Bi-Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I click on the cross button of the online filter
    And I click in the filter field
    Then drop down should be displayed and I select the "Offline " from the dropdown
    And I click on the Apply button
    And I verify the payment plan name "Automation Plan Charges" is displayed in the table
    And I active the switch button to active the payment plan
    Then I click on the cross button in the filter
    And I click in the filter
    And I select the online from the dropdown
    And I click on the Apply button
    And I verify the payment plan name "Automation Plan Charges" is displayed in the table
    And I verify the status of the payment plan is "ONLINE"

    # ---- PART 2: New student enrolls in the plan and pays ----
    Given the student portal is open for student "1000057" with "Domestic" institution "Custom - Colleague - Interac"
    When I click on the " ENROLL IN PAYMENT PLAN " button
    And I click on the dropdown and select the "2027 Summer"
    # Enroll in the plan Part 1 just created. The fixture term is now 27S, so the created
    # "Plan_Bulk_04_<timestamp>" appears under the student's 2027 Summer term. Matched by the
    # "Plan_Bulk_04" prefix (the system appends a timestamp to the name).
    And I Verify the text of payment plan "Plan_Bulk_04"
    And I click on the select button
    # This min/max Estimated plan requires an Estimated Amount (between $500 and $5000) before
    # Calculate, and an installment must be selected after.
    And I enter the estimated amount "1000"
    And I click on the button Calculate
    And I check the checkbox of the Installment 1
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
