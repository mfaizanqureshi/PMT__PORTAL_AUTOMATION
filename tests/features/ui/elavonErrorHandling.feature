@ui @creditcard @errorhandling @sharedSession @elavon
Feature: Elavon Error Handling
  Login and the Student Emulator tab open once; every row after the first reuses that tab.
  Payment method "Discover Card in USD" (no fee) - the amount entered is the amount sent to Elavon.
  Elavon's test host picks the response from the cents of the amount - see the Discover table in
  "ELAVON STP Test Host Pre-programmed Responses" (Rev 02/28/2023).
  Real rows record the response; mocked rows (codes with no Discover trigger) replay it
  with the code and message swapped.

  # TODO: Elavon student and institution to be confirmed
  Background:
    Given the student portal is open for student "1000438" with "Domestic" institution "Custom - Colleague - ACH"

  # Real Elavon declines - also record the response so the mocked rows below can replay it
  Scenario Outline: <processor> decline <scenarioName>
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a partial payment toward your payment plan"
    And I enter the amount "<amount>"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "<paymentMethod>"
    And I select the payment option "<paymentOption>"
    And I click on the Next button in the new tab
    And I record the "<processor>" payment response for code "<code>"
    And I click on the PAY NOW
    Then I verify the error message "<expectedMessage>"
    And I save the "<processor>" payment response for code "<code>" with message "<expectedMessage>"
    And I return to the Payment Center

    # Discover cents -> response: .13 AMOUNT ERROR, .78 INVALID CARD, .41/.43 PICK UP CARD,
    # .51 DECLINED, .54 EXPIRED CARD, .57 TRAN NOT ALLOWED, .58 SERV NOT ALLOWED,
    # .59 SUSPECTED FRAUD, .21 EXCEEDS AMT LMT, .62 RESTRICTED CARD
    Examples: Elavon - Discover
      | processor | paymentMethod        | paymentOption | scenarioName | amount | code | expectedMessage                                          |
      | Elavon    | Discover Card in USD | test          | EL_13        | 1.13   | 13   | Invalid amount or currency conversion field overflow     |
      | Elavon    | Discover Card in USD | test          | EL_14        | 1.78   | 14   | Invalid account number (no such number)                  |
      | Elavon    | Discover Card in USD | test          | EL_41        | 1.41   | 41   | Lost card, pick up (fraud account)                       |
      | Elavon    | Discover Card in USD | test          | EL_43        | 1.43   | 43   | Stolen card, pick up (fraud account)                     |
      | Elavon    | Discover Card in USD | test          | EL_51        | 1.51   | 51   | Not sufficient funds                                     |
      | Elavon    | Discover Card in USD | test          | EL_54        | 1.54   | 54   | Expired card or expiration date is missing               |
      | Elavon    | Discover Card in USD | test          | EL_57        | 1.57   | 57   | Transaction not permitted to cardholder                  |
      | Elavon    | Discover Card in USD | test          | EL_58        | 1.58   | 58   | Transaction not allowed at terminal                      |
      | Elavon    | Discover Card in USD | test          | EL_59        | 1.59   | 59   | Suspected fraud                                          |
      | Elavon    | Discover Card in USD | test          | EL_61        | 1.21   | 61   | Exceeds approval amount limit                            |
      | Elavon    | Discover Card in USD | test          | EL_62        | 1.62   | 62   | Restricted card (card invalid in this region or country) |

  # Discover has no trigger for these codes - replays the recorded response with the code
  # and message swapped. Needs a real Elavon row above to run first.
  # 78, 82, 91, N7 have Visa/Mastercard triggers but not Discover ones (.45 / .91 CALL AUTH CENTER,
  # .82 / .72 plain DECLINED).
  # @mocked
  # Scenario Outline: <processor> mocked decline <scenarioName>
  #   And I click on the MAKE PAYMENT button
  #   And I Select the checbox of "Make a partial payment toward your payment plan"
  #   And I enter the amount "<amount>"
  #   And I click on the button PAY NOW
  #   And I click on the dropdown of the Select Payment method
  #   And I select the payment method "<paymentMethod>"
  #   And I select the payment option "<paymentOption>"
  #   And I click on the Next button in the new tab
  #   And the "<processor>" payment response is mocked as code "<code>" with message "<expectedMessage>"
  #   And I click on the PAY NOW
  #   Then I verify the error message "<expectedMessage>"
  #   And I return to the Payment Center

  #   # amount 1.51 (DECLINED) is only a safe base - the response is replaced
  #   Examples: Elavon - Discover
  #     | processor | paymentMethod        | paymentOption | scenarioName | amount | code | expectedMessage                                                  |
  #     | Elavon    | Discover Card in USD | test          | EL_39        | 1.51   | 39   | No credit account                                                |
  #     | Elavon    | Discover Card in USD | test          | EL_52        | 1.51   | 52   | No checking account                                              |
  #     | Elavon    | Discover Card in USD | test          | EL_53        | 1.51   | 53   | No savings account                                               |
  #     | Elavon    | Discover Card in USD | test          | EL_63        | 1.51   | 63   | Security violation (source is not correct issuer)                |
  #     | Elavon    | Discover Card in USD | test          | EL_64        | 1.51   | 64   | Transaction does not fulfill AML requirement                     |
  #     | Elavon    | Discover Card in USD | test          | EL_78        | 1.51   | 78   | Transaction from new cardholder, and card not properly unblocked |
  #     | Elavon    | Discover Card in USD | test          | EL_82        | 1.51   | 82   | Negative CAM, dCVV, iCVV, or CVV results                         |
  #     | Elavon    | Discover Card in USD | test          | EL_91        | 1.51   | 91   | Issuer or switch is currently unavailable                        |
  #     | Elavon    | Discover Card in USD | test          | EL_93        | 1.51   | 93   | Transaction cannot be completed - violation of law               |
  #     | Elavon    | Discover Card in USD | test          | EL_N7        | 1.51   | N7   | Decline for CVV2 failure                                         |
  #     | Elavon    | Discover Card in USD | test          | EL_N8        | 1.51   | N8   | Transaction amount exceeds preauthorized approval amount         |
  #     | Elavon    | Discover Card in USD | test          | EL_Q1        | 1.51   | Q1   | Card authentication failed                                       |
