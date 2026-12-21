@api
Feature: Login API

	Background:
		Given I have a valid login payload

	@api @create
	Scenario: User can log in with valid credentials
		When I send the login API request
		Then the API response status should be 200
		And the API response should contain a success token or message

	@api @validation
	Scenario: Login fails with an incorrect password
		Given I set the login field "password" to "WrongPassword123!"
		When I send the login API request
		Then the API response status should be a client error
		And the API response should not contain a success token

	# Known issue: QA API currently returns 500 for a non-existent user instead of a 4xx client error
	@api @validation @bug
	Scenario: Login fails with a non-existent user email
		Given I set the login field "userEmail" to "nonexistent.user@example.com"
		When I send the login API request
		Then the API response status should be a client error
		And the API response should not contain a success token

	@api @validation
	Scenario Outline: Login rejects invalid email formats
		Given I set the login field "userEmail" to "<userEmail>"
		When I send the login API request
		Then the API response status should be a client error
		And the API response should not contain a success token

		Examples:
			| userEmail                 |
			| plainaddress              |
			| missing-domain@           |
			| @missing-local.com        |
			| user name@spaced.com      |
			| user@@doubleat.com        |
			| user@domain               |

	@api @validation
	Scenario Outline: Login rejects missing required fields
		Given I set the login field "<field>" to ""
		When I send the login API request
		Then the API response status should be a client error
		And the API response should not contain a success token

		Examples:
			| field     |
			| userEmail |
			| password  |

	@api @injection
	Scenario Outline: Login rejects SQL injection payloads in credential fields
		Given I set the login field "<field>" to "<payload>"
		When I send the login API request
		Then the API response status should be a client error
		And the API response should not expose a database error

		Examples:
			| field     | payload                              |
			| userEmail | ' OR '1'='1                          |
			| userEmail | '; DROP TABLE Users;--               |
			| password  | admin'--                             |
			| userEmail | \" OR \"\"=\"                        |
			| userEmail | ' UNION SELECT NULL,NULL,NULL--      |
