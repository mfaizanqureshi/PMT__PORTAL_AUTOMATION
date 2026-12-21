@api @paymentplan @lifecycle
Feature: Payment Plan API - create and delete
	Test plans are named "API-AUTO-..." and are always deleted at the end,
	even if a scenario fails, so they never pile up on the environment.

	Background:
		Given I am authenticated via the API

	Scenario: A new payment plan can be created and opened
		When I create a test payment plan
		Then the request should succeed
		When I open the test payment plan
		Then the request should succeed
		And the plan should show the name it was created with

	Scenario: A payment plan can be deleted
		When I create a test payment plan
		And I delete the test payment plan
		Then the request should succeed
		When I open the test payment plan
		Then the plan should no longer exist
