@api @account
Feature: Account API

	Background:
		Given I am authenticated via the API

	Scenario: Get the logged-in user's claims
		When I send a GET request to "/v2/Account/GetUserClaims"
		Then the API response status should be 200
		And the API response should be successful
		And the API response field "data.defaultView" should not be empty

	Scenario: Get a user profile by id
		When I send a GET request to "/v2/Account/User?Id={{userId}}"
		Then the API response status should be 200
		And the API response should be successful
		And the API response field "data.email" should not be empty

	Scenario: Get a user's claims by id
		When I send a GET request to "/v2/Account/Claims?Id={{userId}}"
		Then the API response status should be 200
		And the API response should be successful
		And the API response field "data.claims" should not be empty

	Scenario: Get the support user list
		When I send a GET request to "/v2/Account/support-user-list"
		Then the API response status should be 200
		And the API response should be successful

	@validation
	Scenario: Get a user without an id is rejected
		When I send a GET request to "/v2/Account/User"
		Then the API response status should be 400
		And the API response should contain an error message "Id Should not be empty"

	@security
	Scenario Outline: Protected endpoints reject requests without a token
		Given I clear the API auth token
		When I send a GET request to "<path>"
		Then the API response status should be 401

		Examples:
			| path                          |
			| /v2/Account/GetUserClaims     |
			| /v2/Account/support-user-list |
			| /v2/Account/User?Id={{userId}} |

	@security
	Scenario: Protected endpoints reject an invalid token
		Given I use the auth token "bad.token.value"
		When I send a GET request to "/v2/Account/GetUserClaims"
		Then the API response status should be 401
