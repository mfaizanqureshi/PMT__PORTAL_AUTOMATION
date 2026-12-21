# =============================================================================
# Pay Now - select every payment method for each country (V2 public page, no login)
# =============================================================================
# Selects the method, completes Payer Information as the STUDENT, enters the Student
# Information and checks the Confirm & Pay review, clicks CONFIRM, then checks the created
# transaction page and DOWNLOAD INSTRUCTIONS, and fails on any console / API error (report those as bugs). Card methods open a popup after CONFIRM - not covered yet.
#
# Run (PowerShell, from D:\, Node 18+):
#   $env:TEST_ENV='V2'; node scripts/run-cucumber.js tests/features/ui/payNowMethods.feature
# =============================================================================
@ui @payNow @payNowMethods
Feature: Pay Now - select each payment method by country

  Background:
    Given I open the institute search page
    When I search for the institute "ottawa"
    And I select the institute "University of Ottawa"
    And I click on the Pay now button of the institute

  @smoke
  Scenario Outline: <country> - pay with <method>
    When I click on the country dropdown
    And I select the country "<country>"
    And I enter a random pay now amount
    And I select the pay now method "<method>"
    Then the pay now method "<method>" is selected and NEXT is enabled
    When I click NEXT on the pay now page
    And I complete the payer information as the student for "<country>"
    Then I should be on the "Student Information" step
    When I complete the student information
    Then I should be on the "Confirm & Pay" step
    And the confirm and pay review shows my payment details
    And I start monitoring the page for console and API errors
    When I click CONFIRM on the pay now review
    Then the transaction is created and shows my payment details
    When I click DOWNLOAD INSTRUCTIONS
    Then there are no console or API errors

    Examples:
      | country | method |
      | Pakistan | Bank Transfer in US Dollar (USD) |
      | Pakistan | Visa - Debit or Credit in PKR |
      | Pakistan | Mastercard - Debit or Credit in PKR |
      | India | Bank Transfer in Indian Rupee (INR) |
      | India | Visa - Debit or Credit in INR |
      | India | Mastercard - Debit or Credit in INR |
      | United Kingdom | Bank Transfer in British Pound (GBP) |
      | United Kingdom | Trustly Bank Transfer in British Pound (GBP) |
      | United Kingdom | Visa - Debit or Credit in GBP |
      | United Kingdom | Mastercard - Debit or Credit in GBP |
      | United Kingdom | PayPal |
      | United States | Bank Transfer in US Dollar (USD) |
      | United States | Mastercard - Debit or Credit in USD |
      | United States | Visa - Debit or Credit in USD |
      | China | 国内银行间人民币转账Domestic Transfer (RMB) |
      | China | 中国银联在线支付 UnionPay Online Payment |
      | China | 支付宝 Alipay Online Payment |
      | China | 微信支付 WeChat Pay |
      | China | Visa Debit/Credit |
      | China | 万事达 Mastercard: Debit/Credit |
      | Singapore | Bank Transfer in Singapore Dollar (SGD) |
      | Singapore | Visa - Debit or Credit in SGD |
      | Singapore | Mastercard - Debit or Credit in SGD |
      | Singapore | PayPal |
      | Canada | Online Bill Payment |
      | Canada | Bank Transfer in Canadian Dollars (CAD) |
      | Canada | Visa - Debit or Credit in CAD |
      | Canada | Mastercard - Debit or Credit in CAD |
      | Canada | AMEX - American Express in CAD |
      | Canada | PayPal |
      | Malaysia | Bank Transfer in Malaysian Ringgit (MYR) |
      | Malaysia | Visa - Debit or Credit in MYR |
      | Malaysia | Mastercard - Debit or Credit in MYR |
      | Philippines | Bank Transfer in Philippine Peso (PHP) |
      | Philippines | Visa - Debit or Credit in PHP |
      | Philippines | Mastercard - Debit or Credit in PHP |
      | Philippines | PayPal |
      | Vietnam | Bank Transfer in Vietnamese Dong (VND) |
      | Vietnam | Visa - Debit or Credit in VND |
      | Vietnam | Mastercard - Debit or Credit in VND |
