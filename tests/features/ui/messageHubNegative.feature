# Needs before step code:
# - A dataset file with a missing required column, and one with headers but no rows
@ui @regression @messageHub @wip
@sharedSession
Feature: MessageHub - validation
  Templates and campaigns reject incomplete or bad input.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "MessageHub" from the side menu

  @mhTemplateRequired @negative
  Scenario: A template without a name cannot be saved
    When I add a new email template without a name
    Then the "Save" button should be disabled

  @mhDuplicateTemplate @negative
  Scenario: A template name that already exists is not accepted
    Given an email template from this run exists
    When I add a new email template with the same name
    Then I should see a duplicate name message

  @mhBadEmail @negative
  Scenario: Test email to an invalid address is not sent
    Given an email template from this run exists
    When I send a test email to "not-an-email"
    Then I should see an email validation message

  @mhBadDataset @negative
  Scenario: A dataset missing a required column is rejected
    Given an email template from this run exists
    When I add a new campaign using that template
    And I upload the dataset with a missing column
    Then I should see a dataset validation message

  @mhEmptyDataset @negative @added
  Scenario: A dataset with no rows cannot be used for a campaign
    Given an email template from this run exists
    When I add a new campaign using that template
    And I upload the dataset with no rows
    Then I should see "Insufficient Data"
