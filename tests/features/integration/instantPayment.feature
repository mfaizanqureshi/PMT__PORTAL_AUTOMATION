# =============================================================================
# Instant Payment Integration — API + UI in one flow
# =============================================================================
# Flow:
#   1. POST /api/external-system/generate-signature  → x_DATE, x_LOGIN, signature
#   2. POST /api/external-system/transaction          → generates a payment link
#   3. Open that payment link in the browser
#
# Run (PowerShell, from D:\):
#   node scripts/run-cucumber.js tests/features/integration/instantPayment.feature
# =============================================================================

@integration @instantPayment
Feature: Instant Payment — API signature + transaction, then UI payment

  @smoke
  Scenario: Generate a signature, create a transaction, and open the payment link
    Given I generate a signature for the instant payment API
    When I create an instant payment transaction
    Then the API response status should be 200
    When I open the generated payment link in the browser
    And I fill the payer details
    And I add the card payment method
    And I click on the Pay Now button
    And I click on the Confirm button in the popup
    Then I capture the reference ID from the receipt

  # Incremental API-only run: 4 transactions per institute ref, each with a fresh OrderId.
  # Captures the payment-link dataPostGuid (no payment completed).
  @api @incremental
  Scenario: Create transactions in bulk for two institute refs
    When I create 4 instant payment transactions with institute ref "moderncampus"
    And I create 4 instant payment transactions with institute ref "gbcinstant"
    Then I build the transaction ID map by institute

  # Full incremental run: completes each payment end to end and captures the receipt
  # REFERENCE ID. 4 payments per institute ref (8 total).
  @incrementalReceipt @sharedSession
  Scenario: Complete payments and capture reference IDs for two institute refs
    When I complete 4 instant payments and capture reference IDs for institute ref "moderncampus"
    And I complete 4 instant payments and capture reference IDs for institute ref "gbcinstant"
    Then I build the reference ID map by institute

  # gbcinstant only (verifies the Debit/Credit Card tile flow without the moderncampus run).
  @gbcOnly @sharedSession
  Scenario: Complete payments and capture reference IDs for gbcinstant
    When I complete 4 instant payments and capture reference IDs for institute ref "gbcinstant"
    Then I build the reference ID map by institute

  # truinstant only.
  @truOnly @sharedSession
  Scenario: Complete payments and capture reference IDs for truinstant
    When I complete 4 instant payments and capture reference IDs for institute ref "truinstant"
    Then I build the reference ID map by institute
