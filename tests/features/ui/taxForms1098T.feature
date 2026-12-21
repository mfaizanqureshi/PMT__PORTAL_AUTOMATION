# Tax Forms is not in the menu for Custom - Colleague - Interac; it is available on
# Banner 9.3 - International (found in the portal exploration on 2026-11-03).
# Needs before step code:
# - A tax year and a student allowed to receive a 1098-T in Banner 9.3 - International
@ui @regression @taxForms @international @wip
@sharedSession
Feature: Tax Forms (1098-T)
  Admin searches, adds and updates 1098-T forms.

  Background:
    Given the session is ready
    And I select the institution "Banner 9.3 - International" of type "International"
    And I open "Tax Forms" from the side menu

  @txSearch @happy
  Scenario: Search 1098-T forms by year
    When I select the tax year "2026"
    And I search for the 1098-T test student
    Then the results should only show 1098-T forms for that student and year

  @txAdd @happy @destructive
  Scenario: Add a new 1098-T form
    When I click "Add New"
    And I fill the 1098-T details for the 1098-T test student
    And I save the form
    Then the new form should be listed for that student

  @txStatus @happy @destructive
  Scenario: Change a 1098-T form's status
    Given a 1098-T form from this run exists
    When I change its status
    Then the form should show the new status
