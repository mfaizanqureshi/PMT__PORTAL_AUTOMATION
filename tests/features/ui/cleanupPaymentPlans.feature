@cleanup @paymentPlanCleanup
@sharedSession
Feature: Cleanup Payment Plans
  Removes all Plan_Bulk_ plans from QA before a fresh matrix run.
  Covers all four statuses so no plan is left behind.

  @cleanupPlans
  Scenario: Delete all Plan_Bulk_ payment plans
    Given the session is ready
    And I navigate to "https://quality-qa-uni.paymytuition.com/payment-plans"
    When I select the "Incomplete" from the status filter dropdown
    And I click on the Apply button
    Then I delete all plans starting with "Plan_Bulk_"
    When I select the "Online" from the status filter dropdown
    And I click on the Apply button
    Then I delete all plans starting with "Plan_Bulk_"
    When I select the "Offline " from the status filter dropdown
    And I click on the Apply button
    Then I delete all plans starting with "Plan_Bulk_"
    

