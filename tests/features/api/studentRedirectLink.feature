# Needs before step code:
# - Admin API token for a user with the Student Emulator claim (2FA bypass)
# - A second user WITHOUT the "Pay Now" emulator claim
# Link format (uni API StudentRedirectLink):
#   StdPortalLink + payment-center/<slug>?dataPostGuid=<AES-encrypted GUID>[&isUniRedirect=true]
@api @regression @studentRedirect @wip
Feature: Student portal redirect link (dataPostGuid)
  The admin API creates a one-time encrypted link that opens the student portal.

  Background:
    Given I am authenticated to the admin API for "Custom - Colleague - ACH"

  @srLink @happy
  Scenario: The redirect link opens the student payment center
    When I request a redirect link for student "1000030"
    Then the response should succeed with a link to the institution's payment center
    And the link should contain a "dataPostGuid" value
    When I open the link in the browser
    Then the student portal should show student "1000030"

  @srNewGuid @security
  Scenario: Each request creates a different dataPostGuid
    When I request a redirect link for student "1000030" twice
    Then the two "dataPostGuid" values should be different

  @srTampered @security
  Scenario: A tampered dataPostGuid does not open student data
    Given I have a redirect link for student "1000030"
    When I change the "dataPostGuid" value and open the link
    Then the student portal should not show student "1000030"

  @srReuse @security
  Scenario: Reusing an old redirect link is rejected
    Given I have a redirect link for student "1000030" that was already opened
    When I open the same link again in a new browser
    Then the student portal should not show student "1000030"

  @srUniRedirect @security
  Scenario: A user without the Pay Now claim gets a view-only link
    Given I am authenticated as the user without the "Pay Now" emulator claim
    When I request a redirect link for student "1000030"
    Then the link should contain "isUniRedirect=true"
    And the student portal should not allow making a payment

  @srNoToken @security @added
  Scenario Outline: The redirect link API rejects a missing or invalid token
    Given I use the auth token "<token>"
    When I request a redirect link for student "1000030"
    Then the response status should be 401

    Examples:
      | token         |
      |               |
      | invalid-token |

  @srNoEmulatorClaim @security @added
  Scenario: A user without the Student Emulator claim is refused
    Given I am authenticated as the user without the "Student Emulator" claim
    When I request a redirect link for student "1000030"
    Then the response status should be 403

  @srStudentNotFound @negative @added
  Scenario: An unknown student ID is rejected
    When I request a redirect link for student "9999999"
    Then the response should fail with "Student Id is invalid"

  @srOtherInstitution @negative @added
  Scenario: A student on the other portal's plan is refused
    When I request a redirect link for a student on an International payment plan
    Then the response should fail with "Please switch portal to emulate"

  @srExpired @security @added
  Scenario: An old redirect link stops working
    Given I have a redirect link for student "1000030" older than the link lifetime
    When I open the link in a new browser
    Then the student portal should not show student "1000030"

  @srInternational @happy @added
  Scenario: The redirect link works for an International institution
    Given I am authenticated to the admin API for "Custom - Colleague - International"
    When I request a redirect link for the International test student
    Then the response should succeed with a link to the institution's payment center
