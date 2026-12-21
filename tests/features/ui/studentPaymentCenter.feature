# Needs before step code:
# - Student 1000030 in Custom - Colleague - ACH (Domestic); plan enrolled by admin shows an Enroll popup
# - Is going through Make Payment up to the review step safe (no submit)?
# - Faster entry: open the API redirect link directly (see api/studentRedirectLink.feature)
# - Make Payment is checked up to the review step only - submitting a real payment is excluded on purpose
# - Enrolling (changes the student) is in studentEnrollment.feature, International in studentPortalInternational.feature
@ui @regression @studentPortal @wip
Feature: Student portal - Payment Center
  A student (opened through Service Center > Student Emulator) views
  balances, history, statements, refunds, documents and authorizations.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - ACH" of type "Domestic"
    And I open the student portal for student "1000030"

  @spAccountInfo @happy
  Scenario: Account information shows deposits, payment plan and term balances
    When I close the enrollment popup if shown
    Then I should see "Deposits and Pre-Payments", "Enrolled Payment Plan & Billing" and "Term Balances"

  @spEnrollPopupClose @happy
  Scenario: Close the enrollment popup without enrolling
    Then I should see the enrollment popup
    When I close the enrollment popup with the X
    Then the payment center should be usable

  @spAnnouncements @happy
  Scenario: Open announcements and alerts
    When I close the enrollment popup if shown
    And I open "Announcements & Alerts"
    Then I should see the announcements list with its count

  @spBalanceMatch @dataCheck
  Scenario: Term balance matches the admin portal
    When I close the enrollment popup if shown
    And I note the term balance on the student portal
    Then it should equal the student's term balance in the admin service center

  @spMakePayment @happy
  Scenario: Make Payment reaches the review step
    When I close the enrollment popup if shown
    And I click "Make Payment"
    And I go through the payment steps without submitting
    Then I should see the payment review with the amount and fees

  @spMakePaymentInvalid @negative
  Scenario Outline: Make Payment with an invalid amount is blocked
    When I close the enrollment popup if shown
    And I click "Make Payment"
    And I enter the payment amount "<amount>"
    Then I should not be able to go to the next step

    Examples:
      | amount |
      | 0      |
      | -5     |

  @spPaymentLink @happy @destructive
  Scenario: Create a payment link
    When I close the enrollment popup if shown
    And I open the "Payment Links" tab
    And I create a payment link
    Then the payment link should be listed

  @spHistoryFilter @happy
  Scenario: Search and filter payment history by status
    When I close the enrollment popup if shown
    And I open the "Payment History" tab
    And I filter payment history by status "Paid"
    Then every listed payment should have status "Paid"

  @spHistoryDownload @happy
  Scenario Outline: Download payment history
    When I close the enrollment popup if shown
    And I open the "Payment History" tab
    And I download payment history as "<format>"
    Then a "<format>" file should download

    Examples:
      | format |
      | Excel  |
      | PDF    |

  @spPlanHistory @happy
  Scenario: View payment plan history
    When I close the enrollment popup if shown
    And I open the "Payment Plan History" tab
    Then I should see the student's payment plans with installments

  @spStatements @happy
  Scenario: View statements
    When I close the enrollment popup if shown
    And I open "STATEMENTS" in the student portal
    Then I should see at least one statement
    And "Load more" should show older statements when available

  @spRefunds @happy
  Scenario: View outstanding and completed refunds
    When I close the enrollment popup if shown
    And I open "REFUNDS" in the student portal
    Then I should see the "Outstanding Refunds" and "Completed Refunds" tabs

  @spRefundsDownload @happy
  Scenario Outline: Download refunds
    When I close the enrollment popup if shown
    And I open "REFUNDS" in the student portal
    And I click "<button>"
    Then a file should download

    Examples:
      | button         |
      | Excel Download |
      | Pdf Download   |

  @spEDocuments @happy
  Scenario: View e-documents by category
    When I close the enrollment popup if shown
    And I open "E-DOCUMENTS" in the student portal
    Then I should see the documents grid with category, name and year

  @spAuthorizations @happy
  Scenario: View authorizations by status
    When I close the enrollment popup if shown
    And I open "AUTHORIZATIONS" in the student portal
    Then I should see the "Outstanding", "Accepted" and "Declined" tabs

  @spCreateProfile @happy
  Scenario: Create a student profile
    When I close the enrollment popup if shown
    And I open "CREATE PROFILE" in the student portal
    Then I should see the profile form

  @spLanguage @happy
  Scenario: Switch the student portal language
    When I close the enrollment popup if shown
    And I change the language from "English" to another language
    Then the main tabs should show translated labels

  @spHeaderLinks @happy
  Scenario: FAQ's and Contact Us open
    When I close the enrollment popup if shown
    And I open "FAQ's"
    Then I should see the FAQ content
    When I open "Contact Us"
    Then I should see the contact details

  @spPaymentLinkInvalid @negative @added
  Scenario Outline: An invalid payment link is not created
    When I close the enrollment popup if shown
    And I open the "Payment Links" tab
    And I create a payment link with "<problem>"
    Then I should see "<message>"

    Examples:
      | problem          | message                      |
      | a zero amount    | an amount validation message |
      | an invalid email | an email validation message  |

  @spHistoryNoResults @negative @added
  Scenario: Payment history search with no match shows no records
    When I close the enrollment popup if shown
    And I open the "Payment History" tab
    And I search payment history for "NO-SUCH-PAYMENT"
    Then the payment history should show no records

  @spStatementDownload @happy @added
  Scenario: Download a statement
    When I close the enrollment popup if shown
    And I open "STATEMENTS" in the student portal
    And I download the first statement
    Then a file should download
