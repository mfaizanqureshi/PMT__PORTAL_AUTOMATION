@api @paymentplan
Feature: Payment Plan API - read-only

	Background:
		Given I am authenticated via the API

	Scenario: List online payment plans
		When I send a GET request to "/v2/PaymentPlan/payment-plans" with request:
			"""
			{"IsActive":null,"searchKey":null,"limit":5,"offset":0,"status":"[ONLINE]"}
			"""
		Then the API response status should be 200
		And the API response should be successful
		And the API response field "data.records" should not be empty

	Scenario Outline: Plan section "<section>" loads for an existing plan
		When I send a GET request to "/v2/PaymentPlan/payment-plans" with request:
			"""
			{"IsActive":null,"searchKey":null,"limit":1,"offset":0,"status":"[ONLINE]"}
			"""
		And I store "data.records.0.paymentPlanId" from the API response as "planId"
		And I send a GET request to "/v2/PaymentPlan/<section>?Id={{planId}}"
		Then the API response status should be 200
		And the API response should be successful
		And the API response field "data" should not be empty

		Examples:
			| section                 |
			| plan-general-settings   |
			| plan-installments       |
			| plan-latefee            |
			| plan-validations        |
			| enrollment-criteria     |
			| worksheet-configuration |

	Scenario: General settings match the plan list
		When I send a GET request to "/v2/PaymentPlan/payment-plans" with request:
			"""
			{"IsActive":null,"searchKey":null,"limit":1,"offset":0,"status":"[ONLINE]"}
			"""
		And I store "data.records.0.paymentPlanId" from the API response as "planId"
		And I store "data.records.0.planName" from the API response as "planName"
		And I send a GET request to "/v2/PaymentPlan/plan-general-settings?Id={{planId}}"
		Then the API response status should be 200
		And the API response field "data.planName" should equal the stored "planName"

	Scenario Outline: Lookup "<path>" loads
		When I send a GET request to "/v2/PaymentPlan/<path>"
		Then the API response status should be 200
		And the API response should be successful
		And the API response field "<field>" should not be empty

		Examples:
			| path                 | field                  |
			| sort-orders          | data.sortOrders        |
			| previous-term-codes  | data.records           |
			| accumulative-terms   | data.accumulativeTerms |
			| attribute-code-group | data.records           |
			| inbound-files        | data.records           |

	Scenario: List payment methods
		When I send a GET request to "/v2/PaymentPlan/payment-methods" with request:
			"""
			{"limit":0,"offSet":0,"search":""}
			"""
		Then the API response status should be 200
		And the API response should be successful
		And the API response field "data.records" should not be empty

	Scenario: Validate an existing term code
		When I send a GET request to "/v2/PaymentPlan/previous-term-codes"
		And I store "data.records.0.termCode" from the API response as "termCode"
		And I send a GET request to "/v2/PaymentPlan/validate-term-code?termCode={{termCode}}"
		Then the API response status should be 200
		And the API response should be successful

	@validation
	Scenario Outline: Plan section "<section>" requires an Id
		When I send a GET request to "/v2/PaymentPlan/<section>"
		Then the API response status should be 400
		And the API response should contain an error message "Id Should not be empty"

		Examples:
			| section               |
			| plan-general-settings |
			| plan-installments     |

	@validation
	Scenario: Plan section rejects an invalid Id
		When I send a GET request to "/v2/PaymentPlan/plan-general-settings?Id=notARealId"
		Then the API response status should be 400
		And the API response should contain an error message "Id has invalid / no value"

	# Known issue: QA API returns 500 when the request filter is missing instead of a 4xx client error
	@validation @bug
	Scenario: Listing payment plans without a request filter is rejected
		When I send a GET request to "/v2/PaymentPlan/payment-plans"
		Then the API response status should be a client error
