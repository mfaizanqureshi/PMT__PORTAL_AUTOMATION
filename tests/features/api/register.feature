@api
Feature: Register API validation and security

	Background:
		Given I have a valid registration payload

	# Known issue: QA API currently returns 401 for a valid registration payload instead of 200
	@api @create @bug
	Scenario: Register with valid details succeeds
		When I send the register API request
		Then the API response status should be 200

	@api @validation
	Scenario Outline: Register rejects invalid phone number formats
		Given I set the registration field "phoneNumber" to "<phoneNumber>"
		When I send the register API request
		Then the API response status should be a client error
		And the API response should not contain a success token

		Examples:
			| phoneNumber                  |
			| abc-def-ghij                 |
			| 123!@#$%^&*()                |
			| <script>alert(1)</script>    |
			| 0000000000000000000000000000 |
			| ' OR '1'='1                  |

	@api @validation
	Scenario Outline: Register rejects invalid email formats
		Given I set the registration field "email" to "<email>"
		When I send the register API request
		Then the API response status should be a client error
		And the API response should not contain a success token

		Examples:
			| email                     |
			| plainaddress              |
			| missing-domain@           |
			| @missing-local.com        |
			| user name@spaced.com      |
			| user@@doubleat.com        |
			| user@domain              |

	@api @validation
	Scenario Outline: Register rejects missing required fields
		Given I set the registration field "<field>" to ""
		When I send the register API request
		Then the API response status should be a client error
		And the API response should not contain a success token

		Examples:
			| field     |
			| email     |
			| firstName |
			| lastName  |
			| password  |

	@api @injection
	Scenario Outline: Register rejects SQL injection payloads in text fields
		Given I set the registration field "<field>" to "<payload>"
		When I send the register API request
		Then the API response status should be a client error
		And the API response should not expose a database error

		Examples:
			| field     | payload                              |
			| email     | ' OR '1'='1                          |
			| firstName | '; DROP TABLE Users;--               |
			| lastName  | admin'--                              |
			| email     | \" OR \"\"=\"                         |
			| firstName | ' UNION SELECT NULL,NULL,NULL--      |
