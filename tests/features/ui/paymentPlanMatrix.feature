# =============================================================================
# Payment Plan Configuration Matrix
# =============================================================================
# Replaces the 55 near-identical scenarios in customeCollagePP.feature (where 54
# of 55 were byte-identical apart from the plan name) with 55 genuinely distinct
# configurations.
#
# Data: reuses Plan_Bulk_01..Plan_Bulk_55 from src/fixtures/bulkPaymentPlans.json.
# The 55 (termCode, percCode) pairs there are unique and nearly exhaust the
# available space (6 term codes x 10 perc codes = 60, 55 used). A duplicate perc
# code blocks plan creation, so DO NOT run this file and customeCollagePP.feature
# against the same environment in the same pass - they are alternatives.
#
# Tags: every scenario carries a unique @ppmNN tag on purpose. The plan
# description is derived from the scenario's tags (paymentPlanStep.ts), and the
# results-grid lookup matches on that description - so duplicate tag sets would
# make the table assertion ambiguous.
#
# Tiers:
#   A (01-04) floor & ceiling  - minimum viable plan, everything-on maximum
#   B (05-34) pairwise core    - orthogonal spread across the config axes
#   C (35-46) money-math 3-way - down payment x recalculation x prior payments
#   D (47-55) negative         - conditional-mandatory fields left empty
#
# Dates come from the fixture (2027+), so every calendar step uses the
# "1 week after the enrollment start date" variant, never "N days later".
# =============================================================================

@ui @paymentplanmatrix
@sharedSession
Feature: Payment Plan Configuration Matrix

  Background:
    Given the session is ready

# =============================================================================
# TIER A - Floor & ceiling (01-04)
# Proves the mandatory floor submits with every optional block absent, and that
# the plan still submits with every optional block present.
# =============================================================================

@ppm01 @tierA @floor @standard
  Scenario: PPM01 Minimum viable plan - every optional block absent
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_01" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the None radio button for the Setup fee amount:
    And I select the None radio button for the Returned payments:
    And I click on the Next button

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
    And I select the " Weekly" radio button for the payment frequency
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

@ppm02 @tierA @ceiling @fixed
  Scenario: PPM02 Maximum plan - every optional block present, all payment methods
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_02" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Academic Program"
    And I select the Code Value dropdown value is "INFS.CERT | Information Systems Certificate"
    And I click on the Add button
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the fixed plan amount from the plan data
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 500 in the textbox
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Next button

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click on the Yes radio button of "Allow scheduled payments for installment?"
    And I check the checkbox of the "Scheduled payments are required?"
    And I check the checkbox of the "Setup fee is waived for scheduling payments at signup?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment amount:"
    And I enter the amount 150 for down payment amount
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the "Monthly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the Yes radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the perc code from the plan data for the missed transactions
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I select the checkbox of the "ACH"
    And I select the "PMT" from the dropdown of "Payment Method Type"
    And I select the checkbox of the " International Bank Transfer "
    And I select the "CC" from the dropdown of "Payment Method Type"
    And I select the checkbox of the "eWallet"
    And I select the "WIRE" from the dropdown of "Payment Method Type"
    And I select the checkbox of the "EFT"
    And I select the "CA" from the dropdown of "Payment Method Type"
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

@ppm03 @tierA @floor @fixed
  Scenario: PPM03 Minimum plan plus Fixed plan type only
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_03" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the None radio button for the Setup fee amount:
    And I select the None radio button for the Returned payments:
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the fixed plan amount from the plan data

    And I click on the Next button

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency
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

@ppm04 @tierA @floor @estimated
  Scenario: PPM04 Minimum plan plus Estimated plan type only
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

# =============================================================================
# TIER B - Pairwise core (05-34)
# Orthogonal spread across: setup fee (none/amount/pct), returned payment
# (none/amount), enrollment criteria (ignore/3 code types), plan type
# (standard/fixed/estimated), financial aid (off/estimate-only/full), previous
# balance (off/first/evenly), down payment (no/amount/pct), scheduled payments,
# recalculation, late fees, frequency, number of payments, payment methods.
# =============================================================================

@ppm05 @tierB @standard
  Scenario: PPM05 Standard, setup fee amount, no returned charge, FA estimate-only
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_05" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the None radio button for the Returned payments:
    And I enter the AR type and code from the plan data for the setup fee
    And I click on the Next button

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

    And I verify the text "Financial Aid"
    And I click on the radio button "Yes"
    And I click on the radio button "Yes" for the Estimation option
    And I enter the amount 5000 in the text box of "Scholarships"
    And I enter the amount 1000 in the text box of "Grants"
    And I enter the loan amount 500
    And I enter the Other(Sponsor Payments, Contracts etc.) 1000 amount
    And I select the financial aid expiration calander from the plan data
    And I select the financial aid release calander from the plan data
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click on the No radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges to upcoming installment?"
    And I click the radio button of the "Apply additional financial aid to upcoming installment?"
    And I select the "No" radio button for the prior payments to payment plan installments
    And I select the No radio button of the down payment at signup option
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the "Monthly" radio button for the payment frequency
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
    And I activate the payment plan and verify it is "ONLINE"

@ppm06 @tierB @fixed
  Scenario: PPM06 Fixed, setup fee percentage, criteria by Academic Program, full late fees
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_06" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Academic Program"
    And I select the Code Value dropdown value is "INFS.CERT | Information Systems Certificate"
    And I click on the Add button
    And I select the radio button of percentage of starting plan balance
    And I enter the percentage 33 %
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the fixed plan amount from the plan data
    And I click on the Next button

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click on the Yes radio button of "Allow scheduled payments for installment?"
    And I check the checkbox of the "Scheduled payments are required?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment amount:"
    And I enter the amount 150 for down payment amount
    And I select the Yes radio button of the " Is this a pre-collect payment plan?"
    And I select the " Bi-Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I select the radio button of " Missed payment due on next scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I select the checkbox of the "ACH"
    And I select the "PMT" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm07 @tierB @estimated
  Scenario: PPM07 Estimated, no setup fee, criteria by Student Course, down payment percentage
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_07" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Student Course"
    And I select the Code Value dropdown value is "COMM-123 | Business Communications"
    And I click on the Add button
    And I select the None radio button for the Setup fee amount:
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for the returned payment charge
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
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

    And I verify the text "Financial Aid"
    And I click on the radio button "Yes"
    And I click on the radio button "No" for the Estimation option

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click on the Yes radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges to upcoming installment?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment percentage:"
    And I enter the percentage 33.33 in the percentage box
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I select the checkbox of the "ACH"
    And I select the "PMT" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm08 @tierB @standard
  Scenario: PPM08 Standard, both charges set, criteria by Academic Level, recalculation on
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_08" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Student Academic Level"
    And I select the Code Value dropdown value is "JD | Juris Doctor"
    And I click on the Add button
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
    And I click on the Next button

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

    And I verify the text "Financial Aid"
    And I click on the radio button "Yes"
    And I click on the radio button "Yes" for the Estimation option
    And I enter the amount 5000 in the text box of "Scholarships"
    And I enter the amount 1000 in the text box of "Grants"
    And I enter the loan amount 500
    And I enter the Other(Sponsor Payments, Contracts etc.) 1000 amount
    And I select the financial aid expiration calander from the plan data
    And I select the financial aid release calander from the plan data

    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 500 in the textbox
    And I click on the Next button

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click on the No radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid to upcoming installment?"
    And I select the "Yes" radio button for the prior payments to payment plan installments
    And I select the No radio button of the down payment at signup option
    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the "Monthly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the Yes radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the perc code from the plan data for the missed transactions
    And I click on the Next button

    And I select the checkbox of the " International Bank Transfer "
    And I select the "CC" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm09 @tierB @fixed
  Scenario: PPM09 Fixed, setup fee percentage only, FA without estimation, pre-collect
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_09" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the radio button of percentage of starting plan balance
    And I enter the percentage 33 %
    And I select the None radio button for the Returned payments:
    And I enter the AR type and code from the plan data for the setup fee
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the fixed plan amount from the plan data
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click on the Yes radio button of "Allow scheduled payments for installment?"
    And I check the checkbox of the "Scheduled payments are required?"
    And I click the radio button of the "Apply additional charges to upcoming installment?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment amount:"
    And I enter the amount 150 for down payment amount
    And I select the Yes radio button of the " Is this a pre-collect payment plan?"
    And I select the " Bi-Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I select the checkbox of the "eWallet"
    And I select the "WIRE" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm10 @tierB @estimated
  Scenario: PPM10 Estimated, no charges at all, criteria by Academic Program, EFT only
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_10" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Academic Program"
    And I select the Code Value dropdown value is "INFS.CERT | Information Systems Certificate"
    And I click on the Add button
    And I select the None radio button for the Setup fee amount:
    And I select the None radio button for the Returned payments:
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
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

    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click on the No radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid to upcoming installment?"
    And I select the "Yes" radio button for the prior payments to payment plan installments
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment percentage:"
    And I enter the percentage 33.33 in the percentage box
    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I select the checkbox of the "EFT"
    And I select the "CA" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm11 @tierB @fixed
  Scenario: PPM11 Fixed, both charges, no criteria, three payment methods
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_11" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the fixed plan amount from the plan data

    And I click on the Next button

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click on the Yes radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges to upcoming installment?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment amount:"
    And I enter the amount 150 for down payment amount
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the "Monthly" radio button for the payment frequency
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
    And I select the checkbox of the "ACH"
    And I select the "PMT" from the dropdown of "Payment Method Type"
    And I select the checkbox of the " International Bank Transfer "
    And I select the "CC" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm12 @tierB @standard
  Scenario: PPM12 Standard, returned charge only, criteria by Student Course, pre-collect
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_12" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Student Course"
    And I select the Code Value dropdown value is "COMM-123 | Business Communications"
    And I click on the Add button
    And I select the None radio button for the Setup fee amount:
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for the returned payment charge
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
    And I click on the Next button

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

    And I verify the text "Financial Aid"
    And I click on the radio button "Yes"
    And I click on the radio button "Yes" for the Estimation option
    And I enter the amount 5000 in the text box of "Scholarships"
    And I enter the amount 1000 in the text box of "Grants"
    And I enter the loan amount 500
    And I enter the Other(Sponsor Payments, Contracts etc.) 1000 amount
    And I select the financial aid expiration calander from the plan data
    And I select the financial aid release calander from the plan data

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance to first installment?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click on the No radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid to upcoming installment?"
    And I select the "Yes" radio button for the prior payments to payment plan installments
    And I select the No radio button of the down payment at signup option
    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I select the Yes radio button of the " Is this a pre-collect payment plan?"
    And I select the " Bi-Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I select the radio button of " Missed payment due on next scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm13 @tierB @estimated
  Scenario: PPM13 Estimated, setup fee percentage, criteria by Academic Level, eWallet and EFT
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_13" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Student Academic Level"
    And I select the Code Value dropdown value is "JD | Juris Doctor"
    And I click on the Add button
    And I select the radio button of percentage of starting plan balance
    And I enter the percentage 33 %
    And I select the None radio button for the Returned payments:
    And I enter the AR type and code from the plan data for the setup fee
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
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

    And I verify the text "Financial Aid"
    And I click on the radio button "Yes"
    And I click on the radio button "No" for the Estimation option

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click on the Yes radio button of "Allow scheduled payments for installment?"
    And I check the checkbox of the "Scheduled payments are required?"
    And I click the radio button of the "Apply additional charges to upcoming installment?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment percentage:"
    And I enter the percentage 33.33 in the percentage box
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I select the checkbox of the "eWallet"
    And I select the "WIRE" from the dropdown of "Payment Method Type"
    And I select the checkbox of the "EFT"
    And I select the "CA" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm14 @tierB @standard
  Scenario: PPM14 Standard, setup fee only, criteria by Academic Program, recalculation with final installment
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_14" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Academic Program"
    And I select the Code Value dropdown value is "INFS.CERT | Information Systems Certificate"
    And I click on the Add button
    And I select the setup fee amount
    And I enter the amount 100
    And I select the None radio button for the Returned payments:
    And I enter the AR type and code from the plan data for the setup fee
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
    And I click on the Next button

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

    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 500 in the textbox
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click on the No radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid to upcoming installment?"
    And I select the "Yes" radio button for the prior payments to payment plan installments
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment amount:"
    And I enter the amount 150 for down payment amount
    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the "Monthly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the Yes radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the perc code from the plan data for the missed transactions
    And I click on the Next button

    And I select the checkbox of the "ACH"
    And I select the "PMT" from the dropdown of "Payment Method Type"
    And I select the checkbox of the "EFT"
    And I select the "CA" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm15 @tierB @fixed
  Scenario: PPM15 Fixed, no charges, FA estimate-only, international bank transfer
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_15" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the None radio button for the Setup fee amount:
    And I select the None radio button for the Returned payments:
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the fixed plan amount from the plan data
    And I click on the Next button

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click on the Yes radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges to upcoming installment?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the No radio button of the down payment at signup option
    And I select the Yes radio button of the " Is this a pre-collect payment plan?"
    And I select the " Bi-Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I select the checkbox of the " International Bank Transfer "
    And I select the "CC" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm16 @tierB @estimated
  Scenario: PPM16 Estimated, setup fee percentage and returned charge, deny enrollment, CC and eWallet
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_16" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Student Course"
    And I select the Code Value dropdown value is "COMM-123 | Business Communications"
    And I click on the Add button
    And I select the radio button of percentage of starting plan balance
    And I enter the percentage 33 %
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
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

    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click on the No radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid to upcoming installment?"
    And I select the "Yes" radio button for the prior payments to payment plan installments
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment percentage:"
    And I enter the percentage 33.33 in the percentage box
    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I select the checkbox of the "eWallet"
    And I select the "WIRE" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm17 @tierB @standard
  Scenario: PPM17 Standard, both charges, criteria by Academic Level, scheduled payments required
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_17" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Student Academic Level"
    And I select the Code Value dropdown value is "JD | Juris Doctor"
    And I click on the Add button
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
    And I click on the Next button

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

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click on the Yes radio button of "Allow scheduled payments for installment?"
    And I check the checkbox of the "Scheduled payments are required?"
    And I check the checkbox of the "Setup fee is waived for scheduling payments at signup?"
    And I click the radio button of the "Apply additional charges to upcoming installment?"
    And I click the radio button of the "Apply additional financial aid to upcoming installment?"
    And I select the "No" radio button for the prior payments to payment plan installments
    And I select the No radio button of the down payment at signup option
    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I select the Yes radio button of the " Is this a pre-collect payment plan?"
    And I select the "Monthly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I select the radio button of " Missed payment due on next scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm18 @tierB @fixed
  Scenario: PPM18 Fixed, no charges, criteria by Academic Program, FA without estimation
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_18" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Academic Program"
    And I select the Code Value dropdown value is "INFS.CERT | Information Systems Certificate"
    And I click on the Add button
    And I select the None radio button for the Setup fee amount:
    And I select the None radio button for the Returned payments:
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the fixed plan amount from the plan data
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click on the No radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment amount:"
    And I enter the amount 150 for down payment amount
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

    And I select the checkbox of the "ACH"
    And I select the "PMT" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm19 @tierB @estimated
  Scenario: PPM19 Estimated, setup fee percentage and returned charge, no criteria, recalculation
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_19" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the radio button of percentage of starting plan balance
    And I enter the percentage 33 %
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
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

    And I verify the text "Financial Aid"
    And I click on the radio button "Yes"
    And I click on the radio button "Yes" for the Estimation option
    And I enter the amount 5000 in the text box of "Scholarships"
    And I enter the amount 1000 in the text box of "Grants"
    And I enter the loan amount 500
    And I enter the Other(Sponsor Payments, Contracts etc.) 1000 amount
    And I select the financial aid expiration calander from the plan data
    And I select the financial aid release calander from the plan data

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance to first installment?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click on the Yes radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges to upcoming installment?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments
    And I select the No radio button of the down payment at signup option
    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I select the checkbox of the " International Bank Transfer "
    And I select the "CC" from the dropdown of "Payment Method Type"
    And I select the checkbox of the "EFT"
    And I select the "CA" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm20 @tierB @fixed
  Scenario: PPM20 Fixed, setup fee only, criteria by Student Course, down payment percentage, pre-collect
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_20" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Student Course"
    And I select the Code Value dropdown value is "COMM-123 | Business Communications"
    And I click on the Add button
    And I select the setup fee amount
    And I enter the amount 100
    And I select the None radio button for the Returned payments:
    And I enter the AR type and code from the plan data for the setup fee
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the fixed plan amount from the plan data
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click on the Yes radio button of "Allow scheduled payments for installment?"
    And I check the checkbox of the "Scheduled payments are required?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid to upcoming installment?"
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment percentage:"
    And I enter the percentage 33.33 in the percentage box
    And I select the Yes radio button of the " Is this a pre-collect payment plan?"
    And I select the "Monthly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the Yes radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the perc code from the plan data for the missed transactions
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I select the checkbox of the "EFT"
    And I select the "CA" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm21 @tierB @standard
  Scenario: PPM21 Standard, returned charge only, criteria by Academic Level, FA estimate-only
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_21" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Student Academic Level"
    And I select the Code Value dropdown value is "JD | Juris Doctor"
    And I click on the Add button
    And I select the None radio button for the Setup fee amount:
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for the returned payment charge
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
    And I click on the Next button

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

    And I verify the text "Financial Aid"
    And I click on the radio button "Yes"
    And I click on the radio button "Yes" for the Estimation option
    And I enter the amount 5000 in the text box of "Scholarships"
    And I enter the amount 1000 in the text box of "Grants"
    And I enter the loan amount 500
    And I enter the Other(Sponsor Payments, Contracts etc.) 1000 amount
    And I select the financial aid expiration calander from the plan data
    And I select the financial aid release calander from the plan data

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click on the No radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges to upcoming installment?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment amount:"
    And I enter the amount 150 for down payment amount
    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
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

    And I select the checkbox of the "eWallet"
    And I select the "WIRE" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm22 @tierB @estimated
  Scenario: PPM22 Estimated, setup fee percentage only, criteria by Academic Program, late fees on
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_22" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Academic Program"
    And I select the Code Value dropdown value is "INFS.CERT | Information Systems Certificate"
    And I click on the Add button
    And I select the radio button of percentage of starting plan balance
    And I enter the percentage 33 %
    And I select the None radio button for the Returned payments:
    And I enter the AR type and code from the plan data for the setup fee
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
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

    And I verify the text "Financial Aid"
    And I click on the radio button "Yes"
    And I click on the radio button "No" for the Estimation option

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance to first installment?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click on the Yes radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid to upcoming installment?"
    And I select the "Yes" radio button for the prior payments to payment plan installments
    And I select the No radio button of the down payment at signup option
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I select the checkbox of the "ACH"
    And I select the "PMT" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm23 @tierB @standard
  Scenario: PPM23 Standard, both charges, no criteria, FA without estimation, down payment percentage
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_23" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
    And I click on the Next button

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

    And I verify the text "Financial Aid"
    And I click on the radio button "Yes"
    And I click on the radio button "No" for the Estimation option
    And I click on the Next button

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click on the Yes radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges to upcoming installment?"
    And I click the radio button of the "Apply additional financial aid to upcoming installment?"
    And I select the "Yes" radio button for the prior payments to payment plan installments
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment percentage:"
    And I enter the percentage 33.33 in the percentage box
    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the "Monthly" radio button for the payment frequency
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
    And I select the checkbox of the " International Bank Transfer "
    And I select the "CC" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm24 @tierB @fixed
  Scenario: PPM24 Fixed, returned charge only, criteria by Academic Program, pre-collect, late fees
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_24" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Academic Program"
    And I select the Code Value dropdown value is "INFS.CERT | Information Systems Certificate"
    And I click on the Add button
    And I select the None radio button for the Setup fee amount:
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for the returned payment charge
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the fixed plan amount from the plan data
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click on the No radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the No radio button of the down payment at signup option
    And I select the Yes radio button of the " Is this a pre-collect payment plan?"
    And I select the " Bi-Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I select the radio button of " Missed payment due on next scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I click on the Next button

    And I select the checkbox of the "ACH"
    And I select the "PMT" from the dropdown of "Payment Method Type"
    And I select the checkbox of the "eWallet"
    And I select the "WIRE" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm25 @tierB @standard
  Scenario: PPM25 Standard, setup fee percentage, criteria by Student Course, weekly, EFT only
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_25" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Student Course"
    And I select the Code Value dropdown value is "COMM-123 | Business Communications"
    And I click on the Add button
    And I select the radio button of percentage of starting plan balance
    And I enter the percentage 33 %
    And I select the None radio button for the Returned payments:
    And I enter the AR type and code from the plan data for the setup fee
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
    And I click on the Next button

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

    And I verify the text "Financial Aid"
    And I click on the radio button "Yes"
    And I click on the radio button "Yes" for the Estimation option
    And I enter the amount 5000 in the text box of "Scholarships"
    And I enter the amount 1000 in the text box of "Grants"
    And I enter the loan amount 500
    And I enter the Other(Sponsor Payments, Contracts etc.) 1000 amount
    And I select the financial aid expiration calander from the plan data
    And I select the financial aid release calander from the plan data

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click on the Yes radio button of "Allow scheduled payments for installment?"
    And I check the checkbox of the "Scheduled payments are required?"
    And I click the radio button of the "Apply additional charges to upcoming installment?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment amount:"
    And I enter the amount 150 for down payment amount
    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I select the checkbox of the "EFT"
    And I select the "CA" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm26 @tierB @estimated
  Scenario: PPM26 Estimated, setup fee only, criteria by Academic Level, no optional blocks, pre-collect
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_26" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Student Academic Level"
    And I select the Code Value dropdown value is "JD | Juris Doctor"
    And I click on the Add button
    And I select the setup fee amount
    And I enter the amount 100
    And I select the None radio button for the Returned payments:
    And I enter the AR type and code from the plan data for the setup fee
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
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

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click on the No radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid to upcoming installment?"
    And I select the "Yes" radio button for the prior payments to payment plan installments
    And I select the No radio button of the down payment at signup option
    And I select the Yes radio button of the " Is this a pre-collect payment plan?"
    And I select the "Monthly" radio button for the payment frequency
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
    And I activate the payment plan and verify it is "ONLINE"

@ppm27 @tierB @fixed
  Scenario: PPM27 Fixed, no charges, criteria by Student Course, FA estimate-only, recalculation
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_27" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Student Course"
    And I select the Code Value dropdown value is "COMM-123 | Business Communications"
    And I click on the Add button
    And I select the None radio button for the Setup fee amount:
    And I select the None radio button for the Returned payments:
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the fixed plan amount from the plan data
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

    And I click on the Next button

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click on the Yes radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges to upcoming installment?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment percentage:"
    And I enter the percentage 33.33 in the percentage box
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Bi-Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I select the checkbox of the " International Bank Transfer "
    And I select the "CC" from the dropdown of "Payment Method Type"
    And I select the checkbox of the "eWallet"
    And I select the "WIRE" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm28 @tierB @standard
  Scenario: PPM28 Standard, setup fee percentage and returned charge, three payment methods
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_28" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Student Academic Level"
    And I select the Code Value dropdown value is "JD | Juris Doctor"
    And I click on the Add button
    And I select the radio button of percentage of starting plan balance
    And I enter the percentage 33 %
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
    And I click on the Next button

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

    And I verify the text "Financial Aid"
    And I click on the radio button "Yes"
    And I click on the radio button "No" for the Estimation option

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance to first installment?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click on the No radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid to upcoming installment?"
    And I select the "Yes" radio button for the prior payments to payment plan installments
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment amount:"
    And I enter the amount 150 for down payment amount
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency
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
    And I select the checkbox of the "ACH"
    And I select the "PMT" from the dropdown of "Payment Method Type"
    And I select the checkbox of the "EFT"
    And I select the "CA" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm29 @tierB @fixed
  Scenario: PPM29 Fixed, both charges, no criteria, FA estimate-only, scheduled payments required
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_29" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the fixed plan amount from the plan data
    And I click on the Next button

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click on the Yes radio button of "Allow scheduled payments for installment?"
    And I check the checkbox of the "Scheduled payments are required?"
    And I click the radio button of the "Apply additional charges to upcoming installment?"
    And I click the radio button of the "Apply additional financial aid to upcoming installment?"
    And I select the No radio button of the down payment at signup option
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the "Monthly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I select the checkbox of the "ACH"
    And I select the "PMT" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm30 @tierB @estimated
  Scenario: PPM30 Estimated, returned charge only, criteria by Student Course, recalculation, pre-collect
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_30" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Student Course"
    And I select the Code Value dropdown value is "COMM-123 | Business Communications"
    And I click on the Add button
    And I select the None radio button for the Setup fee amount:
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for the returned payment charge
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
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

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click on the No radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "Yes" radio button for the prior payments to payment plan installments
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment amount:"
    And I enter the amount 150 for down payment amount
    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I select the Yes radio button of the " Is this a pre-collect payment plan?"
    And I select the " Bi-Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I select the checkbox of the " International Bank Transfer "
    And I select the "CC" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm31 @tierB @standard
  Scenario: PPM31 Standard, setup fee percentage only, FA without estimation, down payment percentage
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_31" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Academic Program"
    And I select the Code Value dropdown value is "INFS.CERT | Information Systems Certificate"
    And I click on the Add button
    And I select the radio button of percentage of starting plan balance
    And I enter the percentage 33 %
    And I select the None radio button for the Returned payments:
    And I enter the AR type and code from the plan data for the setup fee
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
    And I click on the Next button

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

    And I verify the text "Financial Aid"
    And I click on the radio button "Yes"
    And I click on the radio button "No" for the Estimation option

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance to first installment?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click on the Yes radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges to upcoming installment?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment percentage:"
    And I enter the percentage 33.33 in the percentage box
    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I select the checkbox of the "eWallet"
    And I select the "WIRE" from the dropdown of "Payment Method Type"
    And I select the checkbox of the "EFT"
    And I select the "CA" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm32 @tierB @fixed
  Scenario: PPM32 Fixed, setup fee only, criteria by Academic Level, minimal installment options
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_32" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Student Academic Level"
    And I select the Code Value dropdown value is "JD | Juris Doctor"
    And I click on the Add button
    And I select the setup fee amount
    And I enter the amount 100
    And I select the None radio button for the Returned payments:
    And I enter the AR type and code from the plan data for the setup fee
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the fixed plan amount from the plan data
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click on the No radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid to upcoming installment?"
    And I select the No radio button of the down payment at signup option
    And I select the Yes radio button of the " Is this a pre-collect payment plan?"
    And I select the "Monthly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I select the checkbox of the "ACH"
    And I select the "PMT" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm33 @tierB @estimated
  Scenario: PPM33 Estimated, no charges, criteria by Academic Level, three payment methods
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_33" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Student Academic Level"
    And I select the Code Value dropdown value is "JD | Juris Doctor"
    And I click on the Add button
    And I select the None radio button for the Setup fee amount:
    And I select the None radio button for the Returned payments:
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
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

    And I verify the text "Financial Aid"
    And I click on the radio button "Yes"
    And I click on the radio button "Yes" for the Estimation option
    And I enter the amount 5000 in the text box of "Scholarships"
    And I enter the amount 1000 in the text box of "Grants"
    And I enter the loan amount 500
    And I enter the Other(Sponsor Payments, Contracts etc.) 1000 amount
    And I select the financial aid expiration calander from the plan data
    And I select the financial aid release calander from the plan data
    And I click on the Next button

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click on the Yes radio button of "Allow scheduled payments for installment?"
    And I check the checkbox of the "Scheduled payments are required?"
    And I click the radio button of the "Apply additional charges to upcoming installment?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment amount:"
    And I enter the amount 150 for down payment amount
    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Bi-Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I select the checkbox of the " International Bank Transfer "
    And I select the "CC" from the dropdown of "Payment Method Type"
    And I select the checkbox of the "eWallet"
    And I select the "WIRE" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm34 @tierB @fixed
  Scenario: PPM34 Fixed, setup fee percentage and returned charge, FA estimate-only, pre-collect
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_34" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Student Course"
    And I select the Code Value dropdown value is "COMM-123 | Business Communications"
    And I click on the Add button
    And I select the radio button of percentage of starting plan balance
    And I enter the percentage 33 %
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the fixed plan amount from the plan data
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click on the No radio button of "Allow scheduled payments for installment?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid to upcoming installment?"
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment percentage:"
    And I enter the percentage 33.33 in the percentage box
    And I select the Yes radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency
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
    And I activate the payment plan and verify it is "ONLINE"

# =============================================================================
# TIER C - Money-math 3-way (35-46)
# Down payment x installment recalculation x prior payments x financial aid x
# installment count. These are the combinations where the app recomputes
# per-installment amounts, so 2-way coverage is not enough - the defects here
# need three factors set at once. Every scenario carries a setup fee, a returned
# payment charge and late fees so the fee arithmetic participates too.
# =============================================================================

@ppm35 @tierC @fixed
  Scenario: PPM35 Down payment amount, full recalculation, prior payments yes, 3 installments
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_35" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the fixed plan amount from the plan data
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment amount:"
    And I enter the amount 150 for down payment amount
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the "Monthly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm36 @tierC @fixed
  Scenario: PPM36 Down payment amount, full recalculation, prior payments no, 6 installments
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_36" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the fixed plan amount from the plan data
    And I click on the Next button

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges to upcoming installment?"
    And I click the radio button of the "Apply additional financial aid to upcoming installment?"
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment amount:"
    And I enter the amount 150 for down payment amount
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Bi-Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm37 @tierC @standard
  Scenario: PPM37 Down payment percentage, full recalculation, prior payments yes, 4 installments
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_37" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
    And I click on the Next button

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

    And I verify the text "Financial Aid"
    And I click on the radio button "Yes"
    And I click on the radio button "Yes" for the Estimation option
    And I enter the amount 5000 in the text box of "Scholarships"
    And I enter the amount 1000 in the text box of "Grants"
    And I enter the loan amount 500
    And I enter the Other(Sponsor Payments, Contracts etc.) 1000 amount
    And I select the financial aid expiration calander from the plan data
    And I select the financial aid release calander from the plan data
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "Yes" radio button for the prior payments to payment plan installments
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment percentage:"
    And I enter the percentage 33.33 in the percentage box
    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the "Monthly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm38 @tierC @standard
  Scenario: PPM38 Down payment percentage, adjust-only recalculation, prior payments no, 5 installments
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_38" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
    And I click on the Next button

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

    And I verify the text "Financial Aid"
    And I click on the radio button "Yes"
    And I click on the radio button "No" for the Estimation option
    And I click on the Next button

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges to upcoming installment?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment percentage:"
    And I enter the percentage 33.33 in the percentage box
    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Bi-Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm39 @tierC @estimated
  Scenario: PPM39 No down payment, full recalculation, prior payments yes, 6 installments
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_39" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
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

    And I verify the text "Financial Aid"
    And I click on the radio button "Yes"
    And I click on the radio button "Yes" for the Estimation option
    And I enter the amount 5000 in the text box of "Scholarships"
    And I enter the amount 1000 in the text box of "Grants"
    And I enter the loan amount 500
    And I enter the Other(Sponsor Payments, Contracts etc.) 1000 amount
    And I select the financial aid expiration calander from the plan data
    And I select the financial aid release calander from the plan data
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "Yes" radio button for the prior payments to payment plan installments
    And I select the No radio button of the down payment at signup option
    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm40 @tierC @standard
  Scenario: PPM40 No down payment, no recalculation, no prior payments, no aid, 3 installments
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_40" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
    And I click on the Next button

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

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges to upcoming installment?"
    And I click the radio button of the "Apply additional financial aid to upcoming installment?"
    And I select the "No" radio button for the prior payments to payment plan installments
    And I select the No radio button of the down payment at signup option
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the "Monthly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm41 @tierC @estimated
  Scenario: PPM41 Down payment amount, no recalculation, prior payments yes, aid without estimation
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_41" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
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

    And I verify the text "Financial Aid"
    And I click on the radio button "Yes"
    And I click on the radio button "No" for the Estimation option
    And I click on the Next button

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid to upcoming installment?"
    And I select the "Yes" radio button for the prior payments to payment plan installments
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment amount:"
    And I enter the amount 150 for down payment amount
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm42 @tierC @fixed
  Scenario: PPM42 Down payment percentage, no recalculation, prior payments yes, 6 installments
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_42" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the fixed plan amount from the plan data
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges to upcoming installment?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment percentage:"
    And I enter the percentage 33.33 in the percentage box
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the "Monthly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm43 @tierC @fixed
  Scenario: PPM43 Down payment amount, partial recalculation, no prior payments, no aid
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_43" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the fixed plan amount from the plan data

    And I click on the Next button

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment amount:"
    And I enter the amount 150 for down payment amount
    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Bi-Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm44 @tierC @estimated
  Scenario: PPM44 Down payment percentage, full recalculation, no prior payments, 3 installments
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_44" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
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

    And I verify the text "Financial Aid"
    And I click on the radio button "Yes"
    And I click on the radio button "Yes" for the Estimation option
    And I enter the amount 5000 in the text box of "Scholarships"
    And I enter the amount 1000 in the text box of "Grants"
    And I enter the loan amount 500
    And I enter the Other(Sponsor Payments, Contracts etc.) 1000 amount
    And I select the financial aid expiration calander from the plan data
    And I select the financial aid release calander from the plan data
    And I click on the Next button

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges to upcoming installment?"
    And I click the radio button of the "Apply additional financial aid to upcoming installment?"
    And I select the "No" radio button for the prior payments to payment plan installments
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment percentage:"
    And I enter the percentage 33.33 in the percentage box
    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm45 @tierC @standard
  Scenario: PPM45 No down payment, partial recalculation, prior payments yes, aid without estimation
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_45" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
    And I click on the Next button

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

    And I verify the text "Financial Aid"
    And I click on the radio button "Yes"
    And I click on the radio button "No" for the Estimation option
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "Yes" radio button for the prior payments to payment plan installments
    And I select the No radio button of the down payment at signup option
    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the "Monthly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
    And I activate the payment plan and verify it is "ONLINE"

@ppm46 @tierC @standard
  Scenario: PPM46 Widest money surface - all aid types, previous balance, full recalculation, 6 installments
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_46" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the AR type and code from the plan data for setup fee and returned payment charge
    And I click on the Next button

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

    And I verify the text "Financial Aid"
    And I click on the radio button "Yes"
    And I click on the radio button "Yes" for the Estimation option
    And I enter the amount 5000 in the text box of "Scholarships"
    And I enter the amount 1000 in the text box of "Grants"
    And I enter the loan amount 500
    And I enter the Other(Sponsor Payments, Contracts etc.) 1000 amount
    And I select the financial aid expiration calander from the plan data
    And I select the financial aid release calander from the plan data

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the Yes radio button of "Should first installment due at sign up?"
    And I click on the Yes radio button of "Allow scheduled payments for installment?"
    And I check the checkbox of the "Scheduled payments are required?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "Yes" radio button for the prior payments to payment plan installments
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment amount:"
    And I enter the amount 150 for down payment amount
    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the "Monthly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the AR type and code from the plan data for the late payment fee
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the Yes radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the perc code from the plan data for the missed transactions
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"
    And I select the checkbox of the "ACH"
    And I select the "PMT" from the dropdown of "Payment Method Type"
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

# =============================================================================
# TIER D - Conditional-mandatory negatives (47-55)
# A field that is optional until its parent is switched on, then required. Each
# scenario switches the parent on, leaves the child empty, clicks Next and
# asserts the wizard did NOT advance (the next page's marker text is absent).
# These replace the validation checks that were previously copy-pasted into the
# top of every positive scenario in PaymentPlan.feature.
# =============================================================================

@ppm47 @tierD @negative
  Scenario: PPM47 Plan Description longer than 200 characters is rejected
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button
    When I enter 250 characters in the Plan Description field
    Then I should see the validation text "Plan Description should have maximum length of 200"
    And I clear the Plan Description field

@ppm48 @tierD @negative
  Scenario: PPM48 Empty Plan Name is rejected
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button
    When I clear the Plan Name field for validation
    Then I should see the Plan Name required validation text "Please Enter Plan Name"

@ppm49 @tierD @negative
  Scenario: PPM49 Duplicate Perc Code blocks plan creation
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button
    And I enter the Plan Name, Description, Term code, and duplicate Perc code
    And I click on the Next button expecting the plan creation to fail
    Then I should not see "Payment Plan Charges*" on the page

@ppm50 @tierD @negative @fixed
  Scenario: PPM50 Fixed Payment Plan set to Yes with the amount left empty blocks Next
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_50" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the None radio button for the Setup fee amount:
    And I select the None radio button for the Returned payments:
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I click on the Next button expecting the plan creation to fail
    Then I should not see "Payment frequency:" on the page

@ppm51 @tierD @negative @estimated
  Scenario: PPM51 Estimated Payment Plan set to Yes with min and max left empty blocks Next
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_51" and Description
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
    And I click on the Next button expecting the plan creation to fail
    Then I should not see "Payment frequency:" on the page

@ppm52 @tierD @negative
  Scenario: PPM52 Ignore enrollment criteria set to No with no criteria row blocks Next
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_52" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
    And I select the None radio button for the Setup fee amount:
    And I select the None radio button for the Returned payments:
    And I click on the Next button expecting the plan creation to fail
    Then I should not see "Payment Plan Charges*" on the page

@ppm53 @tierD @negative
  Scenario: PPM53 Down payment set to Yes with the amount left empty blocks Next
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_53" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the None radio button for the Setup fee amount:
    And I select the None radio button for the Returned payments:
    And I click on the Next button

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
    And I select the " Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment amount:"
    And I click on the Next button expecting the plan creation to fail
    Then I should not see "On missed payments:" on the page

@ppm54 @tierD @negative @fixed
  Scenario: PPM54 Restrict minimum eligible charges checked with the amount left empty blocks Next
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_54" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the None radio button for the Setup fee amount:
    And I select the None radio button for the Returned payments:
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the fixed plan amount from the plan data
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "

    And I click on the Next button expecting the plan creation to fail
    Then I should not see "Payment frequency:" on the page

@ppm55 @tierD @negative
  Scenario: PPM55 Stop recalculating installments checked with the day count left empty blocks Next
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_55" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the None radio button for the Setup fee amount:
    And I select the None radio button for the Returned payments:
    And I click on the Next button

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
    And I select the " Weekly" radio button for the payment frequency
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments from the plan data
    And I click on the Build button
    And I select the calander for the first payment from the plan data
    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I click on the Next button expecting the plan creation to fail
    Then I should not see "On missed payments:" on the page
