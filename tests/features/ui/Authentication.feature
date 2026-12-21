@ui @smoke @forgotpassword @authentication @sharedSession
Feature: User Authentication

  @loginlogout @happyflow
  Scenario: Successful login and logout flow
    Given I am on the login page
    When I login with configured test credentials
    Then I should see the payment page
    When I click on the logout button
    Then I should be redirected to the login page

  Scenario: Invalid credentials should show an authentication error
    Given I am on the login page
    When I login with email "invalid.user@example.com" and password "WrongPassword123!"
    Then I should see a login error with message "An error occurred while getting response"

  Scenario: SQL injection payload in email field should be blocked
    Given I am on the login page
    When I login with email "' OR '1'='1" and configured test password
    Then I should remain on the login page
    And I should see a login error with message "Please enter valid email"

  Scenario: SQL injection payload in password field should be blocked
    Given I am on the login page
    When I login with configured test email and password "' OR '1'='1"
    Then I should remain on the login page
    And I should see a login error with message "Invalid Credentials"

  Scenario: Malicious login payload should not create an authenticated session
    Given I am on the login page
    When I login with email "admin'--" and password "1 OR 1=1"
    Then I should not be logged in
    And I should see a login error with message "Please enter valid email"

  # Scenario: Forgot password link opens the password reset page
  #   Given I am on the login page
  #   When I click on the forgot password link
  #   Then I should see the forgot password page

  # Scenario: Invalid email format during password reset should fail validation
  #   Given I am on the login page
  #   When I click on the forgot password link
  #   And I request a password reset for email "not-an-email"
  #   Then I should see a forgot password error with message "valid email"

  # Scenario: Valid email during password reset should show success confirmation
  #   Given I am on the login page
  #   When I click on the forgot password link
  #   And I request a password reset for email "qaautomation@paymytuition.com"
  #   Then I should see a forgot password success message with text "check your email"
