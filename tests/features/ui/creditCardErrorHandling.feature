@ui @creditcard @errorhandling @sharedSession
Feature: Moneris Error Handling
  Error values for each scenario come from src/fixtures/creditCardErrors.json.
  Login and the Student Emulator tab open once; every row after the first reuses that tab.
  enteredAmount + 10% = targetAmount, which is the simulator amount the processor receives.

  Background:
    Given the student portal is open for student "1000171" with "Domestic" institution "Custom - Colleague - Interac"

  Scenario Outline: <processor> decline <scenarioName>
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount of "<scenarioName>" of "<processor>"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "<paymentMethod>"
    And I select the default payment option
    And I click on the Next button in the new tab
    And I click on the PAY NOW
    Then I verify the error message "<expectedMessage>"
    And I return to the Payment Center

    @moneris
    Examples: Moneris
      | processor | paymentMethod         | scenarioName | expectedMessage                                 |
      | Moneris   | Credit Card - Moneris | CC_0.01      | Call for Auth                                   |
      | Moneris   | Credit Card - Moneris | CC_0.02      | Call for Auth / Refer – Issuer Call             |
      | Moneris   | Credit Card - Moneris | CC_0.03      | Merchant Not on File                            |
      | Moneris   | Credit Card - Moneris | CC_0.04      | Pick Up Card (No Fraud)                         |
      | Moneris   | Credit Card - Moneris | CC_0.05      | Declined                                        |
      | Moneris   | Credit Card - Moneris | CC_0.06      | Declined                                        |
      | Moneris   | Credit Card - Moneris | CC_0.07      | Pick Up Card, Special Condition (Fraud Account) |
      | Moneris   | Credit Card - Moneris | CC_0.09      | System Problem / Retry / Duplicate Transaction  |
      | Moneris   | Credit Card - Moneris | CC_0.12      | Invalid Transaction                             |
      | Moneris   | Credit Card - Moneris | CC_0.13      | Invalid Advice Amount                           |
      | Moneris   | Credit Card - Moneris | CC_0.14      | Invalid Account Number                          |
      | Moneris   | Credit Card - Moneris | CC_0.15      | No Such Issuer                                  |
      | Moneris   | Credit Card - Moneris | CC_0.19      | Unable to Authorize                             |
      | Moneris   | Credit Card - Moneris | CC_0.20      | Unable to Authorize                             |
      | Moneris   | Credit Card - Moneris | CC_0.22      | Declined – Error 050                            |
      | Moneris   | Credit Card - Moneris | CC_0.24      | Unable to Process                               |
      | Moneris   | Credit Card - Moneris | CC_0.41      | Lost Card, Pick Up                              |
      | Moneris   | Credit Card - Moneris | CC_0.43      | Stolen Card, Pick Up                            |
      | Moneris   | Credit Card - Moneris | CC_0.46      | Closed Account                                  |
      | Moneris   | Credit Card - Moneris | CC_0.51      | Low Funds                                       |
      | Moneris   | Credit Card - Moneris | CC_0.54      | Expired Card                                    |
      | Moneris   | Credit Card - Moneris | CC_0.57      | Transaction Not Permitted to Cardholder         |
      | Moneris   | Credit Card - Moneris | CC_0.58      | Invalid Transaction                             |
      | Moneris   | Credit Card - Moneris | CC_0.62      | Restricted                                      |
      | Moneris   | Credit Card - Moneris | CC_0.68      | System Timeout                                  |
      | Moneris   | Credit Card - Moneris | CC_0.79      | Stop Payment Order                              |
      | Moneris   | Credit Card - Moneris | CC_0.80      | Revocation of Authorization Order               |
      | Moneris   | Credit Card - Moneris | CC_0.81      | Revocation of All Authorizations Order          |
      | Moneris   | Credit Card - Moneris | CC_0.82      | Verification Data Failed                        |

  # @wip until the success screen locator is confirmed from a real approved payment
  @wip
  Scenario Outline: <processor> approved <scenarioName>
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount of "<scenarioName>" of "<processor>"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "<paymentMethod>"
    And I select the default payment option
    And I click on the Next button in the new tab
    And I click on the PAY NOW
    Then I should see the payment approved
    And I return to the Payment Center

    @moneris
    Examples: Moneris
      | processor | paymentMethod         | scenarioName | expectedResult                |
      | Moneris   | Credit Card - Moneris | CC_0.00      | Approved                      |
      | Moneris   | Credit Card - Moneris | CC_0.08      | Approved / Tran Approved ID   |
      | Moneris   | Credit Card - Moneris | CC_0.23      | Approved / Without Balance    |
      | Moneris   | Credit Card - Moneris | CC_0.83      | Approved                      |
      | Moneris   | Credit Card - Moneris | CC_0.84      | Approved                      |
      | Moneris   | Credit Card - Moneris | CC_0.91      | Approved – 5 Second Delay     |
      | Moneris   | Credit Card - Moneris | CC_0.92      | Approved – 10 Second Delay    |
      | Moneris   | Credit Card - Moneris | CC_0.93      | Approved – 15 Second Delay    |
      | Moneris   | Credit Card - Moneris | CC_0.94      | Approved – 20 Second Delay    |
      | Moneris   | Credit Card - Moneris | CC_0.95      | Approved – 25 Second Delay    |
      | Moneris   | Credit Card - Moneris | CC_0.96      | Approved – 30 Second Delay    |
      | Moneris   | Credit Card - Moneris | CC_0.97      | Approved – 35 Second Delay    |
      | Moneris   | Credit Card - Moneris | CC_0.98      | Approved – 40 Second Delay    |
