# Needs before step code:
# - Module and Category of "Payments by Date" in the Report Hub (a report needs both first;
#   the modules depend on three claims)
# - Student 1000030 for the announcement check on the student portal
# - Name of a test email template that may be edited (subject is restored at the end)
# Template edits are undone and announcements deleted at the end of their scenario.
@ui @regression @reporting @wip
@sharedSession
Feature: Reporting & Communication
  Admin runs reports, edits email templates, reads the email log,
  and manages NSF returns and announcements.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "Reporting & Communication" from the side menu

  @rptRunReport @happy
  Scenario: Run a report from the Report Hub
    When I open the "Report Hub" tab
    And I run the report "Payments by Date"
    Then the report should download or show results

  @rptEditTemplate @happy @destructive
  Scenario: Edit and save an email template
    When I open the "Email Templates" tab
    And I open the test email template and note its subject
    And I change its subject to a unique text and save
    Then the template should show the new subject
    And I restore the template's original subject

  @rptEmailLog @happy
  Scenario: Search the communication ledger and view an email
    When I open the "Communication Ledger" tab
    And I search the email log for student "1000053"
    And I view the first email
    Then I should see the email subject and body

  @rptNsfAdd @happy @destructive
  Scenario: Add a student to NSF return management
    When I open the "NSF Return Management" tab
    And I add student "1000053" to NSF return management
    Then the student should be listed
    And I remove student "1000053" from NSF return management

  @rptAnnouncement @happy @destructive
  Scenario: Create an announcement and see it on the student portal
    When I open the "Announcements" tab
    And I create an announcement with a unique title
    Then the announcement should be listed
    When I emulate student "1000030" for "Custom - Colleague - ACH"
    Then the student portal announcements should include that title
    And I delete the announcement created by this run

  @rptNsfInvalid @negative @added
  Scenario Outline: An invalid NSF student is rejected
    When I open the "NSF Return Management" tab
    And I add student "<studentId>" to NSF return management
    Then I should see "<message>"

    Examples:
      | studentId | message                     |
      | 9999999   | a student not found message |
      | 1000053   | a duplicate student message |

  @rptAnnouncementEdit @happy @destructive @added
  Scenario: Edit and delete an announcement
    Given an announcement from this run exists
    When I change the announcement title to a unique text and save
    Then the announcement should show the new title
    When I delete the announcement created by this run
    Then the announcement should no longer be listed

  @rptAnnouncementExpiry @happy @destructive @added
  Scenario: An expired announcement is not shown to students
    When I open the "Announcements" tab
    And I create an announcement with an end date in the past
    And I emulate student "1000030" for "Custom - Colleague - ACH"
    Then the student portal announcements should not include that title
    And I delete the announcement created by this run

  @rptTemplateNoSubject @negative @added
  Scenario: An email template without a subject cannot be saved
    When I open the "Email Templates" tab
    And I open the test email template
    And I clear its subject
    Then the "Save" button should be disabled

  @rptLedgerEmpty @negative @added
  Scenario: Searching the communication ledger with no match shows no records
    When I open the "Communication Ledger" tab
    And I search the email log for student "9999999"
    Then the grid should show no records
