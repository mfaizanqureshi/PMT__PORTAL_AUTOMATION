@ui @studentportal @sharedSession
Feature: studentPaymentPortal 

  Background:
    Given I am on the login page
    When I login with configured test credentials
    Then I should see the payment page

Scenario: verifying the student should be able to make the payment
Given I have the student id "1000030"
And I click on the side menu
And I click on the "Service Center"
And I click on the " Student Emulator "
And I enter the student id in the textbox of Studnet ID
Then I click on the continue button

And New Tab open and the details of payment is shown
And In new tab I verify the heading "PAYMENT CENTER"
And the "Payment Center " is by default is selected
And I click on the " ENROLL IN PAYMENT PLAN " button
And I click on the dropdown and select the "2026 Fall"
And I Verify the text of payment plan "Standard Payment Plan 26F"
And I click on the details button 
And I verify the popup open title of the payment plan "STANDARD PAYMENT PLAN 26F"
And I close the popup of details
And I click on the select button
And In new tab I verify the text "Estimated Scholarship Amount:"
And I enter the Amount "100" in Estimated Scholarship Amount:
And In new tab I verify the text "Estimated Grant Amount:"
And I enter the Amount "50" in Estimated Grant Amount:
And I click on the button Calculate
And I check the checkbox of the Installment 1
And I click on the Next button in the new tab
And I select the Yes radio button for "Yes, I would like to set up automatic payments with my payment method of choice." 
And I see the popup for Conformation verify the text "Your payment will be paid automatically on each due date."
And I click on the "No" button of the popup
And I select the No radio button for "No, I do not want to set up automatic payments."
And I click on the "Yes" button of the conformation popup
And I click dropdown for the "Select Payment Method"
And I select the value "ACH Payments"
And payment method popup appears
And I enter the first name "Test"
And I enter the last name "lastTest"
And I click on dropdown of the Province/State
And I select the value "Kentucky"
And I enter the zip code "418"
And I enter the email "test@test.com"
And I enter the number "(415) 604-6307"
And I enter the routing number "110000000"
And I enter the confirm routing number "110000000"
And I enter the account number "000123456789"
And I enter the confirm account number "000123456789"
And I enter the payment method Name "Automation Test Card 1"
And I check the checkbox " Set this as your default payment method. "
And I check the checkbox " I agree to the ACH Terms and Conditions for tuition payments. "
And I click on the button ADD 