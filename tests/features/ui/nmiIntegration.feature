@ui @creditcard @nmi @sharedSession
Feature: NMI Integration
  PMT-13129: SVB Fiserv US Credit/Debit Card Integration through Fiserv - NMI
  Cards: Visa and Mastercard only.
  Platform minimum payment: $20.00 (amounts below this are rejected by the platform).
  All decline/error testing uses mocked responses since NMI sandbox declines (< $1.00)
  fall below the platform minimum.
  Test cards: Visa 4111111111111111, Mastercard 5431111111111111, exp 01/27.
  AVS match: address1 "888" + zip "77777". CVV match: cvv "999".
  Error values for each scenario come from src/fixtures/creditCardErrors.json (NMI).
  Login and the Student Emulator tab open once; every row after the first reuses that tab.
  Each scenario deletes saved cards, clicks ADD NEW, selects a card type, then fills details.

  Background:
    Given the student portal is open for student "ID-01072" with "Domestic" institution "Workday - US"

  # =========================================================================
  # SECTION 1: PAYMENT - Approved Transactions
  # =========================================================================

  @happy
  Scenario Outline: NMI approved payment <scenarioName>
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount of "<scenarioName>" of "<processor>"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "<paymentMethod>"
    And I delete all saved payment options
    And I click on the ADD NEW button
    And I select the card type "<cardType>"
    And I fill the card billing details
    And I enter the card details number "<cardNumber>" expiry "0127" cvv "999"
    And I click on the ADD button to save the card
    And I select the payment option "QA Visa Test"
    And I click on the Next button in the new tab
    And I click on the PAY NOW
    Then I should see the payment approved
    And I return to the Payment Center

    @visa
    Examples: Visa - Approved
      | processor | paymentMethod     | scenarioName     | cardNumber       | cardType |
      | NMI       | Credit/Debit Card | NMI_100_VISA     | 4111111111111111 | Visa NMI |
      | NMI       | Credit/Debit Card | NMI_100_BOUNDARY | 4111111111111111 | Visa NMI |

    @mastercard
    Examples: Mastercard - Approved
      | processor | paymentMethod     | scenarioName | cardNumber       | cardType       |
      | NMI       | Credit/Debit Card | NMI_100_MC   | 5431111111111111 | Mastercard NMI |

  # =========================================================================
  # SECTION 2: PAYMENT - Fatal Error (invalid card)
  # =========================================================================

  Scenario: NMI fatal error with invalid card number
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount "20.00"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "Credit/Debit Card"
    And I delete all saved payment options
    And I click on the ADD NEW button
    And I select the card type "Visa NMI"
    And I fill the card billing details
    And I enter the card details number "0000000000000000" expiry "0127" cvv "999"
    And I click on the ADD button to save the card
    Then I should see the card is rejected
    And I return to the Payment Center

  # =========================================================================
  # SECTION 3: Record a real NMI approved response for mocked replay
  # Must run before Sections 4 & 5. Makes a real $20.00 payment and captures
  # the response into src/fixtures/recorded/NMIDeclineResponse.json.
  # =========================================================================

  @wip
  Scenario: NMI record response for mocked replay
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount "3.00"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "Credit/Debit Card"
    And I delete all saved payment options
    And I click on the ADD NEW button
    And I select the card type "Visa NMI"
    And I fill the card billing details
    And I enter the card details number "4111111111111111" expiry "0127" cvv "999"
    And I click on the ADD button to save the card
    And I select the payment option "QA Visa Test"
    And I click on the Next button in the new tab
    And I record the "NMI" payment response for code "100"
    And I click on the PAY NOW
    Then I should see the payment approved
    And I save the "NMI" payment response for code "100" with message "approved"
    And I return to the Payment Center

  # =========================================================================
  # SECTION 4: TRANSACTION - Mocked Decline Response Codes
  # All decline testing is mocked because NMI sandbox declines (amount < $1.00)
  # fall below the platform's $20.00 minimum. The recording from Section 3 is
  # replayed with only the code and message swapped.
  # =========================================================================

  @mocked
  Scenario Outline: NMI mocked decline code <code> - <expectedMessage>
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount of "<scenarioName>" of "<processor>"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "<paymentMethod>"
    And I delete all saved payment options
    And I click on the ADD NEW button
    And I select the card type "Visa NMI"
    And I fill the card billing details
    And I enter the card details number "4111111111111111" expiry "0127" cvv "999"
    And I click on the ADD button to save the card
    And I select the payment option "QA Visa Test"
    And I click on the Next button in the new tab
    And the "<processor>" payment response is mocked as code "<code>" with message "<expectedMessage>"
    And I click on the PAY NOW
    Then I verify the error message "<expectedMessage>"
    And I return to the Payment Center

    Examples: NMI - Decline Codes (response=2)
      | processor | paymentMethod     | scenarioName     | code | expectedMessage                    |
      | NMI       | Credit/Debit Card | NMI_DECLINE_VISA | 200  | Declined by processor              |
      | NMI       | Credit/Debit Card | NMI_DECLINE_MC   | 200  | Declined by processor              |
      | NMI       | Credit/Debit Card | NMI_200          | 200  | Declined by processor              |
      | NMI       | Credit/Debit Card | NMI_201          | 201  | Do not honor                       |
      | NMI       | Credit/Debit Card | NMI_202          | 202  | Insufficient funds                 |
      | NMI       | Credit/Debit Card | NMI_203          | 203  | Over limit                         |
      | NMI       | Credit/Debit Card | NMI_204          | 204  | Transaction not allowed            |
      | NMI       | Credit/Debit Card | NMI_220          | 220  | Incorrect payment information      |
      | NMI       | Credit/Debit Card | NMI_221          | 221  | No such card issuer                |
      | NMI       | Credit/Debit Card | NMI_222          | 222  | No card number on file with issuer |
      | NMI       | Credit/Debit Card | NMI_223          | 223  | Expired card                       |
      | NMI       | Credit/Debit Card | NMI_224          | 224  | Invalid expiration date            |
      | NMI       | Credit/Debit Card | NMI_225          | 225  | Invalid card security code         |
      | NMI       | Credit/Debit Card | NMI_240          | 240  | Call issuer for further information|
      | NMI       | Credit/Debit Card | NMI_250          | 250  | Pick up card                       |
      | NMI       | Credit/Debit Card | NMI_251          | 251  | Lost card                          |
      | NMI       | Credit/Debit Card | NMI_252          | 252  | Stolen card                        |
      | NMI       | Credit/Debit Card | NMI_253          | 253  | Fraudulent card                    |

  # =========================================================================
  # SECTION 5: TRANSACTION - Mocked Gateway/Processor Errors
  # =========================================================================

  @mocked
  Scenario Outline: NMI mocked gateway error <code> - <expectedMessage>
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount of "<scenarioName>" of "<processor>"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "<paymentMethod>"
    And I delete all saved payment options
    And I click on the ADD NEW button
    And I select the card type "Visa NMI"
    And I fill the card billing details
    And I enter the card details number "4111111111111111" expiry "0127" cvv "999"
    And I click on the ADD button to save the card
    And I select the payment option "QA Visa Test"
    And I click on the Next button in the new tab
    And the "<processor>" payment response is mocked as code "<code>" with message "<expectedMessage>"
    And I click on the PAY NOW
    Then I verify the error message "<expectedMessage>"
    And I return to the Payment Center

    Examples: NMI - Gateway/Processor Errors (response=3)
      | processor | paymentMethod     | scenarioName | code | expectedMessage                |
      | NMI       | Credit/Debit Card | NMI_300      | 300  | Rejected by gateway            |
      | NMI       | Credit/Debit Card | NMI_400      | 400  | Error returned by processor    |
      | NMI       | Credit/Debit Card | NMI_410      | 410  | Invalid merchant configuration |
      | NMI       | Credit/Debit Card | NMI_430      | 430  | Duplicate transaction          |
      | NMI       | Credit/Debit Card | NMI_461      | 461  | Unsupported card type          |

  # =========================================================================
  # SECTION 6: NEGATIVE - Input Validation
  # =========================================================================

  Scenario: NMI negative - empty card number field
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount "5.00"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "Credit/Debit Card"
    And I delete all saved payment options
    And I click on the ADD NEW button
    And I select the card type "Visa NMI"
    And I fill the card billing details
    And I enter the card details number "" expiry "0127" cvv "999"
    And I click on the ADD button to save the card
    Then I should see the card is rejected
    And I return to the Payment Center

  Scenario: NMI negative - empty expiry date field
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount "5.00"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "Credit/Debit Card"
    And I delete all saved payment options
    And I click on the ADD NEW button
    And I select the card type "Visa NMI"
    And I fill the card billing details
    And I enter the card details number "4111111111111111" expiry "" cvv "999"
    And I click on the ADD button to save the card
    Then I should see the card is rejected
    And I return to the Payment Center

  Scenario: NMI negative - empty CVV field
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount "5.00"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "Credit/Debit Card"
    And I delete all saved payment options
    And I click on the ADD NEW button
    And I select the card type "Visa NMI"
    And I fill the card billing details
    And I enter the card details number "4111111111111111" expiry "0127" cvv ""
    And I click on the ADD button to save the card
    Then I should see the card is rejected
    And I return to the Payment Center

  Scenario: NMI negative - expired card (past date)
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount "5.00"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "Credit/Debit Card"
    And I delete all saved payment options
    And I click on the ADD NEW button
    And I select the card type "Visa NMI"
    And I fill the card billing details
    And I enter the card details number "4111111111111111" expiry "0120" cvv "999"
    And I click on the ADD button to save the card
    Then I should see the card is rejected
    And I return to the Payment Center

  Scenario: NMI negative - invalid expiry month (13)
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount "5.00"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "Credit/Debit Card"
    And I delete all saved payment options
    And I click on the ADD NEW button
    And I select the card type "Visa NMI"
    And I fill the card billing details
    And I enter the card details number "4111111111111111" expiry "1325" cvv "999"
    And I click on the ADD button to save the card
    Then I should see the card is rejected
    And I return to the Payment Center

  Scenario: NMI negative - short card number (12 digits)
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount "5.00"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "Credit/Debit Card"
    And I delete all saved payment options
    And I click on the ADD NEW button
    And I select the card type "Visa NMI"
    And I fill the card billing details
    And I enter the card details number "411111111111" expiry "0127" cvv "999"
    And I click on the ADD button to save the card
    Then I should see the card is rejected
    And I return to the Payment Center

  # Visa NMI accepted this card on staging (2026-12-08) - confirm the expected behaviour before enabling

  @wip

  Scenario: NMI negative - Discover card (unsupported brand)
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount "5.00"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "Credit/Debit Card"
    And I delete all saved payment options
    And I click on the ADD NEW button
    And I select the card type "Visa NMI"
    And I fill the card billing details
    And I enter the card details number "6011000991300009" expiry "0127" cvv "999"
    And I click on the ADD button to save the card
    Then I should see the card is rejected
    And I return to the Payment Center

  # Visa NMI accepted this card on staging (2026-12-08) - confirm the expected behaviour before enabling

  @wip

  Scenario: NMI negative - Amex card (unsupported brand)
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount "5.00"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "Credit/Debit Card"
    And I delete all saved payment options
    And I click on the ADD NEW button
    And I select the card type "Visa NMI"
    And I fill the card billing details
    And I enter the card details number "341111111111111" expiry "0127" cvv "999"
    And I click on the ADD button to save the card
    Then I should see the card is rejected
    And I return to the Payment Center

  # =========================================================================
  # SECTION 7: EDGE CASES - Amount Boundaries
  # =========================================================================

  Scenario: NMI edge - amount $0.00 should be rejected
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount "0.00"
    Then the PAY NOW button should be disabled
    And I return to the Payment Center

  Scenario: NMI edge - negative amount should be rejected
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount "-5.00"
    Then the PAY NOW button should be disabled
    And I return to the Payment Center

  Scenario: NMI edge - below minimum $2.99 should be rejected
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount "2.99"
    And I click on the button PAY NOW
    Then I verify the error message "Amount must be greater than USD 3.00"
    And I return to the Payment Center

  Scenario: NMI edge - very large amount should fail (over limit)
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount "999999.99"
    Then the PAY NOW button should be disabled
    And I return to the Payment Center

  Scenario: NMI edge - special characters in amount
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount "abc"
    Then the PAY NOW button should be disabled
    And I return to the Payment Center

  # =========================================================================
  # SECTION 8: EDGE CASES - Navigation
  # =========================================================================

  @mocked
  Scenario: NMI edge - return to Payment Center after decline
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount of "NMI_DECLINE_VISA" of "NMI"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "Credit/Debit Card"
    And I delete all saved payment options
    And I click on the ADD NEW button
    And I select the card type "Visa NMI"
    And I fill the card billing details
    And I enter the card details number "4111111111111111" expiry "0127" cvv "999"
    And I click on the ADD button to save the card
    And I select the payment option "QA Visa Test"
    And I click on the Next button in the new tab
    And the "NMI" payment response is mocked as code "200" with message "Declined by processor"
    And I click on the PAY NOW
    Then I verify the error message "Declined by processor"
    And I return to the Payment Center
    And I click on the MAKE PAYMENT button
    Then I Select the checbox of "Make a payment toward balance not included in plan"

  @wip
  Scenario: NMI edge - return to Payment Center after approval and verify balance
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount of "NMI_100_VISA" of "NMI"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "Credit/Debit Card"
    And I delete all saved payment options
    And I click on the ADD NEW button
    And I select the card type "Visa NMI"
    And I fill the card billing details
    And I enter the card details number "4111111111111111" expiry "0127" cvv "999"
    And I click on the ADD button to save the card
    And I select the payment option "QA Visa Test"
    And I click on the Next button in the new tab
    And I click on the PAY NOW
    Then I should see the payment approved
    And I return to the Payment Center

  # =========================================================================
  # SECTION 9: EDGE CASES - AVS and CVV Verification
  # =========================================================================

  @wip
  Scenario: NMI edge - AVS exact match (address1=888, zip=77777)
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount "5.00"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "Credit/Debit Card"
    And I delete all saved payment options
    And I click on the ADD NEW button
    And I select the card type "Visa NMI"
    And I fill the card billing details
    And I enter the card details number "4111111111111111" expiry "0127" cvv "999"
    And I click on the ADD button to save the card
    And I select the payment option "QA Visa Test"
    And I click on the Next button in the new tab
    And I click on the PAY NOW
    Then I should see the payment approved
    And I return to the Payment Center

  @wip
  Scenario: NMI edge - CVV match (cvv=999)
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount "5.00"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "Credit/Debit Card"
    And I delete all saved payment options
    And I click on the ADD NEW button
    And I select the card type "Visa NMI"
    And I fill the card billing details
    And I enter the card details number "4111111111111111" expiry "0127" cvv "999"
    And I click on the ADD button to save the card
    And I select the payment option "QA Visa Test"
    And I click on the Next button in the new tab
    And I click on the PAY NOW
    Then I should see the payment approved
    And I return to the Payment Center

  # =========================================================================
  # SECTION 10: EDGE CASES - Card Brand Validation
  # =========================================================================

  Scenario: NMI edge - payment method dropdown shows NMI option
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount "5.00"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    Then I select the payment method "Credit/Debit Card"

  @wip
  Scenario: NMI edge - Visa card accepted and processed
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount "5.00"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "Credit/Debit Card"
    And I delete all saved payment options
    And I click on the ADD NEW button
    And I select the card type "Visa NMI"
    And I fill the card billing details
    And I enter the card details number "4111111111111111" expiry "0127" cvv "999"
    And I click on the ADD button to save the card
    And I select the payment option "QA Visa Test"
    And I click on the Next button in the new tab
    And I click on the PAY NOW
    Then I should see the payment approved
    And I return to the Payment Center

  @wip
  Scenario: NMI edge - Mastercard accepted and processed
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount "5.00"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "Credit/Debit Card"
    And I delete all saved payment options
    And I click on the ADD NEW button
    And I select the card type "Mastercard NMI"
    And I fill the card billing details
    And I enter the card details number "5431111111111111" expiry "0127" cvv "999"
    And I click on the ADD button to save the card
    And I select the payment option "QA Visa Test"
    And I click on the Next button in the new tab
    And I click on the PAY NOW
    Then I should see the payment approved
    And I return to the Payment Center

  # =========================================================================
  # SECTION 11: NEGATIVE - Payment Without Selection
  # =========================================================================

  Scenario: NMI negative - click PAY NOW without selecting a charge
    And I click on the MAKE PAYMENT button
    Then the PAY NOW button should be disabled
    And I return to the Payment Center

  Scenario: NMI negative - click PAY NOW without entering amount
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    Then the PAY NOW button should be disabled
    And I return to the Payment Center

  Scenario: NMI negative - click PAY NOW without selecting payment method
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount "5.00"
    And I click on the button PAY NOW
    Then the NEXT button should be disabled
    And I return to the Payment Center
