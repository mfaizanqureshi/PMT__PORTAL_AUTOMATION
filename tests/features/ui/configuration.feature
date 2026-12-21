# Needs before step code:
# - Configuration is shared by every test. Which changes are safe in QA, and how do we undo them?
# - @cfgRefunds saves the current value back: a smoke check of the save call only.
#   Field-level checks (required, format, claim) are in the new review sheet.
@ui @regression @configuration @wip
@sharedSession
Feature: Configuration
  Admin manages payment, refund, term code and other institution settings.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "Configuration" from the side menu

  @cfgAddPaymentType @happy @destructive
  Scenario: Add a payment configuration
    When I open the "Payments Configuration" tab
    And I add a payment configuration with a unique description
    Then the new configuration should be listed
    And I deactivate the payment configuration created by this run

  @cfgRequiredDate @negative
  Scenario: A payment configuration without a start date is rejected
    When I open the "Payments Configuration" tab
    And I add a payment configuration without a start date
    Then I should see a required date message

  @cfgRefunds @happy
  Scenario: Update the refund configuration
    When I open the "Refunds Configuration" tab
    And I save the "AP Type" (Accounts Payable type used to post refunds to the SIS) with its current value
    Then I should see a success message for the update

  @cfgInstitutionDetails @happy
  Scenario: View institution details
    When I open the "Institution Details" tab
    Then I should see the institution name "Custom - Colleague - Interac"

  @cfgTabInvalid @negative @added
  Scenario Outline: A configuration tab rejects an invalid value
    When I open the "<tab>" tab
    And I enter "<value>" in the first editable field and submit
    Then I should see a validation message

    Examples:
      | tab                        | value |
      | Deposits                   | -1    |
      | Return / Chargeback - Fees | abc   |
      | Term Codes                 |       |
