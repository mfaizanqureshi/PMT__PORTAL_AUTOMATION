# Needs before step code:
# - An International student with an active plan in Custom - Colleague - International
@ui @regression @studentPortal @international @wip
Feature: Student portal (International)
  An International student opens the payment center.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - International" of type "International"
    And I open the student portal for the International test student

  @spInternational @happy
  Scenario: International student portal opens on the payment center
    Then I should see the payment center for that student
