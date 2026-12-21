# Needs before step code:
# - A test email address that may receive campaign emails in QA
# - A small dataset file (CSV/Excel) with the columns MessageHub expects
# - Is sending a real campaign allowed in QA, or only "send test email"?
@ui @regression @messageHub @wip
@sharedSession
Feature: MessageHub (Email Campaigns)
  Admin creates an email template, builds a campaign from a dataset,
  and sends it.
  Campaign statuses: Initiated, In Progress, Completed. Download is only for
  Completed and delete only for Initiated. There is no schedule or cancel.

  Background:
    Given the session is ready
    And I select the institution "Custom - Colleague - Interac" of type "Domestic"
    And I open "MessageHub" from the side menu

  @mhTemplate @happy @destructive
  Scenario: Create an email template
    When I add a new email template with a unique name
    And I add a merge field to the body
    And I save the template
    Then the template should be listed as active

  @mhTestEmail @happy
  Scenario: Send a test email from a template
    Given an email template from this run exists
    When I send a test email to the QA test address
    Then I should see a success message for the test email

  @mhCampaign @happy @destructive
  Scenario: Create and send a campaign from a dataset
    Given an email template from this run exists
    When I add a new campaign using that template
    And I upload the test dataset
    And I send the campaign
    Then the campaign should be listed with status "Initiated"
    When the campaign reaches status "Completed"
    Then I can download the campaign results

  @mhEditTemplate @happy @destructive @added
  Scenario: Edit an email template
    Given an email template from this run exists
    When I change the template body and save
    Then the template should show the new body

  @mhDeleteCampaign @happy @destructive @added
  Scenario: Delete a campaign that is still Initiated
    Given an email template from this run exists
    When I add a new campaign using that template
    And I upload the test dataset
    Then the campaign should be listed with status "Initiated"
    When I delete that campaign
    Then the campaign should no longer be listed

  @mhDeleteTemplate @happy @destructive @added
  Scenario: Delete an email template
    Given an email template from this run exists
    When I delete that template
    Then the template should no longer be listed
