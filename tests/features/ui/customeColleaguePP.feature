# SUPERSEDED by paymentPlanMatrix.feature. Kept for reference/comparison only.
# Tagged @legacy because it drives the SAME Plan_Bulk_01..55 fixture rows as the matrix
# file: the 55 (termCode, percCode) pairs are unique and near-exhaustive (6 x 10 = 60
# possible, 55 used), and a duplicate perc code is rejected server-side. Running both
# files against one environment fails ~50 scenarios. Glob runs exclude @legacy.
@ui @smoke @paymentplanbulk @legacy
@sharedSession
Feature: Payment Plan Bulk Creation

  Background:
    Given the session is ready

@SPP @YesForIgnorEnrollmentCriteria @noneForSetupFee @noforfinancialAid
Scenario: Fill Payment Plan details for Plan_Bulk_01
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

  #------------General Settings------------------#
    And I enter the Plan Name "Plan_Bulk_01" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

  #------------ Enrollment & Setup------------------#
    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the None radio button for the Setup fee amount:
    And I select the None radio button for the Returned payments:
    And I click on the Next button

  #------------  Worksheet Items ------------------#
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
  
  #------------Installments------------------#
    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 3 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 3 and select the date 1 week after the enrollment start date
    And I click on the Next button

  #------------ Late Fees & Plan Migration ------------------#
    And I click on the Next button

  #------------ Validate & Activate ------------------#
    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    #--------------------Start for plan live ----------------------------#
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
   #-------------------End for plan live -------------------------------#

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan2 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_02
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_02" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan3 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_03
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_03" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan4 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_04
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_04" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan5 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_05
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
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan6 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_06
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_06" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan7 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_07
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_07" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan8 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_08
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_08" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan9 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_09
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_09" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan10 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_10
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_10" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan11 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_11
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
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan12 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_12
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_12" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan13 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_13
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_13" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan14 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_14
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_14" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan15 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_15
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_15" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan16 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_16
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_16" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan17 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_17
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_17" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan18 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_18
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_18" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan19 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_19
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_19" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan20 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_20
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_20" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan21 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_21
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_21" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan22 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_22
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_22" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan23 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_23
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
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan24 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_24
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_24" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan25 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_25
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_25" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan26 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_26
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_26" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan27 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_27
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_27" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan28 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_28
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_28" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan29 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_29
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
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan30 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_30
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_30" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan31 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_31
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_31" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan32 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_32
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_32" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan33 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_33
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_33" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan34 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_34
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_34" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan35 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_35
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
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan36 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_36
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
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan37 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_37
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
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan38 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_38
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
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan39 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_39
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
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan40 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_40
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
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan41 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_41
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
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan42 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_42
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
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan43 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_43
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
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan44 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_44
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
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan45 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_45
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
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan46 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_46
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
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan47 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_47
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_47" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan48 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_48
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_48" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan49 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_49
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_49" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan50 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_50
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_50" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan51 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_51
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_51" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan52 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_52
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_52" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan53 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_53
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_53" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan54 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_54
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_54" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"

@bulkplan55 @customeCollague
  Scenario: Fill Payment Plan details for Plan_Bulk_55
    Given I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button

    And I enter the Plan Name "Plan_Bulk_55" and Description
    And I enter the Term code in the textbox
    And I enter the perc code in the textbox
    And I select the start date and end date for the plan
    And I click on the Next button

    And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan
    And I select the setup fee amount
    And I enter the amount 100
    And I select the Returned payment charge amount 25
    And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
    And I click on the Next button

    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox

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
    And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
    And I enter the amount 1000 in the textbox of deny enrollment

    And I click on the Yes radio button of the Previous Balance Option
    And I select the radio button of the "Apply previous balance evenly to all installments?"
    And I select the "Select All" from the dropdown of the term code
    And I click on the Next button

    And I click on the No radio button of "Should first installment due at sign up?"
    And I click the radio button of the "Apply additional charges evenly to all installments?"
    And I click the radio button of the "Apply additional financial aid evenly to all installment?"
    And I select the "No" radio button for the prior payments to payment plan installments

    And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
    And I check the checkbox of the " Stop recalculating installments that are due in "
    And I enter the 5 days
    And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

    And I select the No radio button of the " Is this a pre-collect payment plan?"
    And I select the " Weekly" radio button for the payment frequency

    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 week after the enrollment start date
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 1 week after the enrollment start date
    And I click on the Next button

    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
    And I select the radio button of " Missed payment processed across remaining scheduled payment"
    And I select the No radio button of " Remove Student from Payment Plan:"
    And I enter the 3 for the " Number of missed transactions"
    And I enter the percode of the " Number of missed transactions"

    And I select the radio button of the " Enroll in remaining scheduled payments?​"
    And I check the checkbox of the " Ignore missed payment fee"
    And I check the checkbox of the " Ignore Grace Days"
    And I click on the Next button

    And I check the checkbox of the Credit card
    And I select the "PMTC" from the dropdown of "Payment Method Type"

    And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
    And I check on the close button of the terms and conditions
    And I click on the submit button

    Then I should redirect to payment plan page verify the url contains "payment-plans"
