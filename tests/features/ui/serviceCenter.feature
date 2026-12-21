# Needs before step code:
# - Student on an International plan (for the "switch portal" check)
# - Domestic student with no email (for "Email not found")
# - Institution with payment plans off (for "not configured")
# Messages come from uni API ServiceCenterWriteOnlyRepository.StudentRedirectLink.
@ui @regression @serviceCenter @wip
@sharedSession
Feature: Service Center and Student Account Management
  Admin finds a student and opens the student portal as that student.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - ACH" of type "Domestic"
    And I open "Service Center" from the side menu

  @scSearch @happy
  Scenario: Search a student and open details
    When I search the service center for student "1000030"
    And I open the student's details
    Then I should see the student's payment plan details

  @scEmulate @happy
  Scenario: Emulate a student
    When I open the "Student Emulator" tab
    And I emulate student "1000030"
    Then the student portal should open on the payment center
    And it should show student "1000030"

  @scEmulateInvalid @negative
  Scenario Outline: Emulating an invalid student ID shows an error
    When I open the "Student Emulator" tab
    And I emulate student "<studentId>"
    Then I should see the message "Student Id is invalid"

    Examples:
      | studentId |
      | 9999999   |
      | abc       |

  @scEmulateOtherPortal @negative
  Scenario: Emulating a student on the other portal's plan shows a switch message
    When I open the "Student Emulator" tab
    And I emulate a student who is on an International payment plan
    Then I should see a message to switch portal to emulate

  @scEmulateNoEmail @negative
  Scenario: Emulating a Domestic student with no email shows an error
    When I open the "Student Emulator" tab
    And I emulate a Domestic student with no email
    Then I should see the message "Email not found"

  @scNotConfigured @negative
  Scenario: Emulating in an institution without payment plans shows an error
    Given I select an institution with payment plans turned off
    And I open "Service Center" from the side menu
    When I open the "Student Emulator" tab
    And I emulate student "1000030"
    Then I should see an "institute not configured" message

  @samSearch @happy
  Scenario: Search a student in Student Account Management
    Given I open "Student Account Management" from the side menu
    When I search the student account for "1000030"
    Then I should see the student's account details

  @scEditStudent @happy @destructive @added
  Scenario: Edit a student's contact details
    When I search the service center for student "1000030"
    And I open the student's details
    And I change the student's phone number and save
    Then the student's details should show the new phone number
    And I restore the student's original phone number

  @scNoResults @negative @added
  Scenario: Searching an unknown student shows no records
    When I search the service center for student "9999999"
    Then the grid should show no records
