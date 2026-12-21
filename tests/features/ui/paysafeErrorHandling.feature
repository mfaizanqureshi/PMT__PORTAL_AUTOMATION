@ui @creditcard @errorhandling @sharedSession @paysafe
Feature: Paysafe Error Handling
  Error values for each scenario come from src/fixtures/creditCardErrors.json (Paysafe).
  Login and the Student Emulator tab open once; every row after the first reuses that tab.
  Real rows (3009, 3022) use Paysafe sandbox amounts and record the response;
  mocked rows (3012, 3049) replay it with the code and message swapped.

  # TODO: Paysafe student and institution to be confirmed
  Background:
    Given the student portal is open for student "1000171" with "Domestic" institution "Custom - Colleague - Interac"

  # Real Paysafe declines - also record the response so the mocked rows below can replay it
  Scenario Outline: <processor> decline <scenarioName>
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount of "<scenarioName>" of "<processor>"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "<paymentMethod>"
    And I select the default payment option
    And I click on the Next button in the new tab
    And I record the "<processor>" payment response for code "<code>"
    And I click on the PAY NOW
    Then I verify the error message "<expectedMessage>"
    And I save the "<processor>" payment response for code "<code>" with message "<expectedMessage>"
    And I return to the Payment Center

    Examples: Paysafe
      | processor | paymentMethod | scenarioName | code | expectedMessage                                        |
      | Paysafe   | Credit Card   | PS_3009      | 3009 | Your request has been declined by the issuing bank.    |
      | Paysafe   | Credit Card   | PS_3022      | 3022 | The card has been declined due to insufficient funds.  |

  # Paysafe sandbox has no trigger for these codes - replays the recorded response
  # with the code and message swapped. Needs a real Paysafe row above to run first.
  @mocked
  Scenario Outline: <processor> mocked decline <scenarioName>
    And I click on the MAKE PAYMENT button
    And I Select the checbox of "Make a payment toward balance not included in plan"
    And I enter the amount of "<scenarioName>" of "<processor>"
    And I click on the button PAY NOW
    And I click on the dropdown of the Select Payment method
    And I select the payment method "<paymentMethod>"
    And I select the default payment option
    And I click on the Next button in the new tab
    And the "<processor>" payment response is mocked as code "<code>" with message "<expectedMessage>"
    And I click on the PAY NOW
    Then I verify the error message "<expectedMessage>"
    And I return to the Payment Center

    Examples: Paysafe
      | processor | paymentMethod | scenarioName | code | expectedMessage                                                                                                  |
      | Paysafe   | Credit Card   | PS_3012      | 3012 | Your request has been declined by the issuing bank because the credit card expiry date submitted is invalid.    |
      | Paysafe   | Credit Card   | PS_3049      | 3049 | The bank has requested that you retrieve the card from the cardholder – the credit card has expired.            |
