@ui @smoke @paymentplan
@sharedSession
Feature: Payment Plan

  Background:
    Given the session is ready

@standardpaymentplan @customeCollague
  Scenario: Fill Payment Plan details with Standard payment plan
    Given I have a term code available
    And I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button
    #Validate field limits before entering valid payment plan data
    When I enter 250 characters in the Plan Description field
    Then I should see the validation text "Plan Description should have maximum length of 200"
    And I clear the Plan Description field
    When I clear the Plan Name field for validation
    Then I should see the Plan Name required validation text "Please Enter Plan Name"
    And I enter the Plan Name, Description, Term code, and Perc code
    And I select the start date 0 days later and end date 25 days later
    And I click on the Next button
    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Academic Program"
    And I select the Code Value dropdown value is "INFS.CERT | Information Systems Certificate"
    And I click on the Add button
    And I select the setup fee amount
    And I enter the amount 50
    And I select the Returned payment charge amount 25
    And I enter the same random AR type and AR code for setup fee and returned payment charge
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
    And I click on the Next button
    #--Start--------Standard Payment Plan----------End--#
    And I verify the text "Payment Plan Charges*"
    And I Enter the text "Automation Plan Charges"
    And I click on the "Select Details Code(s) or Category Code"
    And After that Righ side panel should be displayed
    And I click on the Search box and Search for code "CRSFE"
    And I click on the checkbox of the first code in the search result
    And I click on the right add button 4 time to add all the four codes to the left side
    Then select the first and second value
    Then click on the add button
    And I click on the save button
    Then I verify the code "CRSFE" is saved
    And I verify the text "Financial Aid"
    Then I verify the text "Include Financial Aid and/or Memo’s in payment plan?"
    And I click on the radio button "Yes" 
    Then I verify the text "Allow student to estimate aid only?"
    And I click on the radio button "Yes" for the Estimation option
    Then I verify the two text "Details" and "Max Value" are displayed
    And I enter the amount 5000 in the text box of "Scholarships"
    And I enter the amount 1000 in the text box of "Grants"
    And select the calander of expiration date and select the date 25 days later
    And select the calander of Estimated Release Date and select the date 30 days later
    #And will add Enrollment Limitations, Previous Balance Option and Limit Item to Percentage	Limit Item to Amount next plan
    And I click on the Next button
    And I verify the text "Require down payment at signup?" 
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment amount:"
    And I enter the amount 150 for down payment amount
    #And I select the radio button "Down payment percentage:"
    And I verify the text "Allow scheduled payments for installment?"
    And I select the "Yes" radio button for the first installment
    And I check the checkbox for the Scheduled payments are required?
    #And I verify the text "Apply prior payments to payment plan installments"
    #And I select the "Yes" radio button for the prior payments to payment plan installments
    And I verify the text "Payment frequency:"
    And I select the "Monthly" radio button for the payment frequency
    And I verify the text "Installment partition:"
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 days later
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 2 days later
    And I click on the Next button
    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I will enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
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
 
@fixedpaymentplan @customeCollague
  Scenario: Fill Payment Plan details with Fixed payment plan
    Given I have a term code available
    And I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button
    #Validate field limits before entering valid payment plan data
    When I enter 250 characters in the Plan Description field
    Then I should see the validation text "Plan Description should have maximum length of 200"
    And I clear the Plan Description field
    When I clear the Plan Name field for validation
    Then I should see the Plan Name required validation text "Please Enter Plan Name"
    And I enter the Plan Name, Description, Term code, and Perc code
    And I select the start date 0 days later and end date 25 days later
    And I click on the Next button
    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Student Course"
    And I select the Code Value dropdown value is "COMM-123 | Business Communications"
    And I click on the Add button
    And I select the setup fee amount
    And I enter the amount 50
    And I select the Returned payment charge amount 25
    And I enter the same random AR type and AR code for setup fee and returned payment charge
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
    And I click on the Next button
    #--Start--------Fixed Payment Plan------------#
    And I verify the text "Fixed Payment Plan"
    And I select the Yes radio button of fixedpaymentplan
    And I enter the amount 5000 in amount text box
    And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
    And I enter the amount 100 in the textbox
     #----------Fixed Payment Plan----------End--#
    And I click on the Next button
    And I verify the text "Require down payment at signup?" 
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment amount:"
    And I enter the amount 150 for down payment amount
    #And I select the radio button "Down payment percentage:"
    And I verify the text "Allow scheduled payments for installment?"
    And I select the "Yes" radio button for the first installment
    And I check the checkbox for the Scheduled payments are required?
    #And I verify the text "Apply prior payments to payment plan installments"
    #And I select the "Yes" radio button for the prior payments to payment plan installments
    And I verify the text "Payment frequency:"
    And I select the "Monthly" radio button for the payment frequency
    And I verify the text "Installment partition:"
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 3 days later
    And I enter the Number of payments: 4 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 4 days later
    And I click on the Next button
    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I will enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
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


@estimatedpaymentplan @customeCollague
  Scenario: Fill Payment Plan details with Estimated payment plan
    Given I have a term code available
    And I click on the side menu
    When I click on "Payment Plan" in the side menu
    And I click on the "Add New" button
    #Validate field limits before entering valid payment plan data
    When I enter 250 characters in the Plan Description field
    Then I should see the validation text "Plan Description should have maximum length of 200"
    And I clear the Plan Description field
    When I clear the Plan Name field for validation
    Then I should see the Plan Name required validation text "Please Enter Plan Name"
    And I enter the Plan Name, Description, Term code, and Perc code
    And I select the start date 0 days later and end date 25 days later
    And I click on the Next button
    And I click on the Add new button for the Payment Plan Enrollment Criteria*
    Then I should see the Create Payment Plan Enrollment Criteria side panel
    When I click on the Code Group dropdown
    And I select the "Attribute" in the dropdown
    And I select the Code Type dropdown "Student Academic Level"
    And I select the Code Value dropdown value is "JD | Juris Doctor"
    And I click on the Add button
    And I select the setup fee amount
    And I enter the amount 50
    And I select the Returned payment charge amount 25
    And I enter the same random AR type and AR code for setup fee and returned payment charge
    And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
    And I click on the Next button
    #--Start--------Estimated Payment Plan------------#
    And I verify the text "Estimated Payment Plan"
    And I select the Yes radio button of estimatedpaymentplan
    And I enter the Estimated Plan Min Amount 500
    And I enter the Estimated Plan Max Amount 5000
    And I select the calander 2 days after the today
    #----------Estimated Payment Plan----------End--#
    And I verify the text "Payment Plan Charges*"
    And I Enter the text "Automation Plan Charges"
    And I click on the "Select Details Code(s) or Category Code"
    And After that Righ side panel should be displayed
    And I click on the Search box and Search for code "CRSFE"
    And I click on the checkbox of the first code in the search result
    And I click on the right add button 4 time to add all the four codes to the left side
    Then select the first and second value
    Then click on the add button
    And I click on the save button
    Then I verify the code "CRSFE" is saved
    And I verify the text "Financial Aid"
    Then I verify the text "Include Financial Aid and/or Memo’s in payment plan?"
    And I click on the radio button "Yes" 
    Then I verify the text "Allow student to estimate aid only?"
    And I click on the radio button "Yes" for the Estimation option
    Then I verify the two text "Details" and "Max Value" are displayed
    And I enter the amount 5000 in the text box of "Scholarships"
    And I enter the amount 1000 in the text box of "Grants"
    And select the calander of expiration date and select the date 25 days later
    And select the calander of Estimated Release Date and select the date 30 days later
    #And will add Enrollment Limitations, Previous Balance Option and Limit Item to Percentage	Limit Item to Amount next plan
    And I click on the Next button
    And I verify the text "Require down payment at signup?" 
    And I select the yes radio button of the down payment at signup option
    And I select the radio button "Down payment amount:"
    And I enter the amount 150 for down payment amount
    #And I select the radio button "Down payment percentage:"
    And I verify the text "Allow scheduled payments for installment?"
    And I select the "Yes" radio button for the first installment
    And I check the checkbox for the Scheduled payments are required?
    #And I verify the text "Apply prior payments to payment plan installments"
    #And I select the "Yes" radio button for the prior payments to payment plan installments
    And I verify the text "Payment frequency:"
    And I select the "Monthly" radio button for the payment frequency
    And I verify the text "Installment partition:"
    And I select the "Equal Installments" radio button for the installment partition
    And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 3 days later
    And I enter the Number of payments: 5 in the text box of "Number of payments:"
    And I click on the Build button
    And I select the calander for the first payment of 1 of 5 and select the date 4 days later
    And I click on the Next button
    And I enter the amount 50 in the text box of "Late payment fee amount:"
    And I verify the text "Payment is late after (Days):" and enter the day 5
    And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
    And I will enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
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

 
# @paymentplan @customeCollague
# Scenario: Fill Payment Plan details with Happy flow payment plan
#     Given I have a term code available
#     And I click on the side menu
#     When I click on "Payment Plan" in the side menu
#     And I click on the "Add New" button

#   #--------------------Start of Page General Settings-------------------------------#
#     When I enter 250 characters in the Plan Description field
#     Then I should see the validation text "Plan Description should have maximum length of 200"
#     And I clear the Plan Description field
#     When I clear the Plan Name field for validation
#     Then I should see the Plan Name required validation text "Please Enter Plan Name"

#     And I verify the text "Copy Payment Plan" and enable the toggle of plan migration?
#     And I click on the dropdown and in the dropdown search for the plan name "test migration plan"

#     And I enter the Plan Name and Description
#     And I enter the Term code in the textbox
#     And I enter the perc code in the textbox
#     And I select the start date 1 days later and end date 25 days later
#     And I click on the Next button
#   #--------------------End of Page General Settings-------------------------------#

#   #--------------------Start of Page Enrollment & Setup-------------------------------#
#     And I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan

#     And I click on the Add new button for the Payment Plan Enrollment Criteria*
#     Then I should see the Create Payment Plan Enrollment Criteria side panel
#     When I click on the Code Group dropdown
#     And I select the "Attribute" in the dropdown
#     And I select the Code Type dropdown "Academic Program"
#     And I select the Code Value dropdown value is "INFS.CERT | Information Systems Certificate"
#     And I click on the Add button
#     And I click on the delete button of the Payment Plan Enrollment Criteria* 
#     Then I see the Confirmation needed popup
#     And I click on the Yes button of popup
#     And I click on the No button of popup
#     And I click on the edit of the Payment Plan Enrollment Criteria*

#     And I select the radio button of percentage of starting plan balance
#     And I enter the percentage 33 %
#     And I select the setup fee amount
#     And I enter the amount 100
#     And I select the Returned payment charge amount 25
#     And I check the checkbox of the "Remove student from payment plan for any returned payment"
#     And I verify the text "Number of Returned Transaction" And enter the 1 in the Enter returned transaction
#     And I verify the text "Perc Code" and enter the negative perc code "SETUP"
#     And I enter the same random AR type(STAR) and AR code(LATE) for setup fee and returned payment charge
#     And I click on the "No" radio item of "Ignore enrollment criteria and include all students in the payment plan"
#     And I click on the Next button
#   #--------------------End of Page Enrollment & Setup-------------------------------#

#   #--------------------Start of Page  Worksheet Items-------------------------------#

#     #--Standard/Fixed/Estimated/Prior/Edit/Rollback Payment Plan--#

#     #--Start--------Fixed Payment Plan------------#
#     And I verify the text "Fixed Payment Plan"
#     And I select the Yes radio button of fixedpaymentplan
#     And I enter the amount 5000 in amount text box
#     And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
#     And I enter the amount 100 in the textbox
#      #----------Fixed Payment Plan----------End--#

#     #--Start--------Estimated Payment Plan------------#
#     And I verify the text "Estimated Payment Plan"
#     And I select the Yes radio button of estimatedpaymentplan
#     And I enter the Estimated Plan Min Amount 500
#     And I enter the Estimated Plan Max Amount 5000
#     And I select the calander 2 days after the today
#     #----------Estimated Payment Plan----------End--#

#     And I verify the text "Payment Plan Charges*"
#     And I Enter the text "Automation Plan Charges"
#     And I click on the "Select Details Code(s) or Category Code"
#     And After that Righ side panel should be displayed
#     And I click on the Search box and Search for code "CRSFE"
#     And I click on the checkbox to select the add courses
#     And I click on the right add button 4 time to add all the four codes to the left side
#     Then select the first and second value
#     Then click on the add button
#     And I click on the save button
#     Then I verify the code "CRSFE" is saved

#     And I verify the text "Financial Aid"
#     Then I verify the text "Include Financial Aid and/or Memo’s in payment plan?"
#     And I click on the radio button "Yes"
#     And I click on the radio button "No"
#     Then I verify the text "Allow student to estimate aid only?"
#     And I click on the radio button "Yes" for the Estimation option
#     And I click on the radio button "No" for the Estimation option

#     Then I verify the two text "Details" and "Max Value" are displayed
#     And I enter the amount 5000 in the text box of "Scholarships"
#     And I enter the amount 1000 in the text box of "Grants"
#     And I enter the loan amount 500
#     And I enter the Other(Sponsor Payments, Contracts etc.) 1000 amount

#     And select the calander of expiration date and select the date 25 days later
#     And select the calander of Estimated Release Date and select the date 30 days later

#     And I check the checkbox of the " Restrict enrollment to students with a minimum in eligible charges of: $ "
#     And I enter the amount 500 in the textbox
#     And I check the checkbox of the " Deny enrollment if unpaid balance from previous term(s) exceeds: $ "
#     And I enter the amount 1000 in the textbox of deny enrollment

#     And I click on the Yes radio button of the Previous Balance Option
#     And I select the radio button of the "Apply previous balance to first installment?"
#     And I select the radio button of the "Apply previous balance evenly to all installments?"
#     And I select the "Select All" from the dropdown of the term code
#     And I click on the Next button
#   #--------------------End of Page Worksheet Items -------------------------------#

#   #--------------------start of Page Installment-------------------------------#
#     And I verify the text "Should first installment due at sign up?"
#     And I click on the Yes radio button of "Should first installment due at sign up?"
#     And I click on the No radio button of "Should first installment due at sign up?"
#     And I verify the text "Allow scheduled payments for installment?"
#     And I click on the Yes radio button of "Allow scheduled payments for installment?"
#     And I click on the No radio button of "Allow scheduled payments for installment?"
#     And I check the checkbox of the "Scheduled payments are required?"
#     And I check the checkbox of the "Setup fee is waived for scheduling payments at signup?"
#     And I click the radio button of the "Apply additional charges to upcoming installment?"
#     And I click the radio button of the "Apply additional charges evenly to all installments?"

#     And I click the radio button of the "Apply additional financial aid to upcoming installment?"
#     And I click the radio button of the "Apply additional financial aid evenly to all installment?"

#     And I verify the text "Apply prior payments to payment plan installments"
#     And I select the "Yes" radio button for the prior payments to payment plan installments
#     And I select the "No" radio button for the prior payments to payment plan installments

#     And I verify the text "Require down payment at signup?"
#     And I select the yes radio button of the down payment at signup option
#     And I select the No radio button of the down payment at signup option
#     And I select the radio button "Down payment amount:"
#     And I enter the amount 150 for down payment amount
#     And I select the radio button "Down payment percentage:"
#     And I enter the percentage 33.33 in the percentage box

#     And I verify the text "Installment Recalculation"
#     And I check the checkbox of the " Should remaining installments adjust if new charges are added to the student account? "
#     And I check the checkbox of the " Stop recalculating installments that are due in "
#     And I enter the 5 days
#     And I check the checkbox of the "All remaining charges should be applied to the final installment; disregard recalculation days. "

#     And I select the Yes radio button of the " Is this a pre-collect payment plan?"
#     And I select the No radio button of the " Is this a pre-collect payment plan?"
#     And I verify the text "Payment frequency:"
#     And I select the "Monthly" radio button for the payment frequency
#     And I select the " Bi-Weekly" radio button for the payment frequency
#     And I select the " Weekly" radio button for the payment frequency

#     And I verify the text "Installment partition:"
#     And I select the "Equal Installments" radio button for the installment partition
#     And I select the calander of the "Admin Enroll/Bulk Upload Release Date" and the date should be calculated 1 days later
#     And I enter the Number of payments: 5 in the text box of "Number of payments:"
#     And I click on the Build button
#     And I select the calander for the first payment of 1 of 5 and select the date 2 days later
#     And I click on the Next button
#     #--------------------End of Page Installment-------------------------------#

#     #--------------------Start of Page Late Fees & Plan Migration-------------------------------#
#     And I enter the amount 50 in the text box of "Late payment fee amount:"

#     And I verify the text "Payment is late after (Days):" and enter the day 5
#     And I verify the text "Ignore late fee if amount is less or equal to:" and enter the amount 500
#     And I enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge
#     And I verify the text "On missed payments:"
#     And I select the radio button of " Missed payment due on next scheduled payment"
#     And I select the radio button of " Missed payment processed across remaining scheduled payment"
#     And I select the Yes radio button of " Remove Student from Payment Plan:"
#     And I select the No radio button of " Remove Student from Payment Plan:"
#     And I enter the 3 for the " Number of missed transactions"
#     And I enter the percode of the " Number of missed transactions"

#     And I verify the text " On late enrollments:"
#     And I select the radio button of the " Missed payments due at signup?"
#     And I select the radio button of the " Enroll in remaining scheduled payments?​"
#     And I check the checkbox of the " Ignore missed payment fee"
#     And I check the checkbox of the " Ignore Grace Days"

#     And I verify the text "Payment Plan Rollover"
#     And I click on the dropdown for selecting the payment plan
#     Then dropdown open I search for the plan
#     And plan name is "abcd"
#     And I select the payment plan 
#     And I select the Yes radio button of the " Post set up fee at enrollment:"
#     And I select the No radio button of the " Post set up fee at enrollment:"
#     And I select the Yes radio button of the " Schedule payments for new plan if scheduled in original plan:"
#     And I select the No radio button of the " Schedule payments for new plan if scheduled in original plan:"
#     And I click on the Next button
#     #--------------------End of Page Late Fees & Plan Migration-------------------------------#

#     #--------------------Start of Page Validate & Activate -------------------------------#
#     And I check the checkbox of the Credit card
#     And I select the "PMTC" from the dropdown of "Payment Method Type"
#     And I select the checkbox of the "ACH"
#     And I select the "PMT" from the dropdown of "Payment Method Type"
#     And I select the checkbox of the " International Bank Transfer "
#     And I select the "CC" from the dropdown of "Payment Method Type"
#     And I select the checkbox of the "eWallet"
#     And I select the "WIRE" from the dropdown of "Payment Method Type"
#     And I select the checkbox of the "EFT"
#     And I select the "CA" from the dropdown of "Payment Method Type"

#     And I check on the eye button of the payment plan agreement and verify the text "Payment Plan Agreement"
#     And I check on the close button of the terms and conditions
#     And I click on the submit button
#     #--------------------End of Page Validate & Activate -------------------------------#

#     #--------------------Start for plan live -------------------------------#
#     Then I should redirect to payment plan page verify the url contains "payment-plans"
#     And I click on the cross button of the online filter
#     And I click in the filter field
#     Then drop down should be displayed and I select the "Offline " from the dropdown
#     And I click on the Apply button
#     And I verify the payment plan name "Automation Plan Charges" is displayed in the table
#     And I active the switch button to active the payment plan
#     Then I click on the cross button in the filter
#     And I click in the filter
#     And I select the online from the dropdown
#     And I click on the Apply button
#     And I verify the payment plan name "Automation Plan Charges" is displayed in the table
#     And I verify the status of the payment plan is "ONLINE"
# #--------------------End for plan live -------------------------------#
