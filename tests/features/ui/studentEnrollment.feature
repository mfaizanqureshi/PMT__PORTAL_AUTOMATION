# Changes student 1000030 (enrolls the admin-assigned plan), so it is kept apart from
# studentPaymentCenter.feature and must run after it. Needs: a way to reset the
# enrollment, or a separate student with an admin-assigned plan.
@ui @regression @studentPortal @wip
Feature: Student portal - enroll in an admin-assigned plan
  A student enrolls in the payment plan an administrator assigned.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - ACH" of type "Domestic"
    And I open the student portal for student "1000030"

  @spEnroll @happy @destructive
  Scenario: Enroll from the popup
    Then I should see the enrollment popup
    When I click "Enroll" in the popup
    Then the plan registration should complete
