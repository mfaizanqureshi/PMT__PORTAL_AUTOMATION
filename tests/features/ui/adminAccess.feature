# Login, logout and wrong password are already covered in Authentication.feature.
# Needs before step code:
# - A way to read the 2FA code in tests (test mailbox or a QA bypass code)
# - Is a 2FA lockout wanted? None exists in the portal today.
# From the code: API token life is 200 minutes. Idle timeout: a dialog after 1500 s (25 min)
# with a 20 s countdown, then logout. 2FA resend countdown is 180 s.
@ui @regression @access @wip
Feature: Admin portal access
  Only a signed-in user with a valid second factor can reach the admin portal.

  @accDirectUrlNoLogin @security @added
  Scenario Outline: Opening a page without logging in goes to the login page
    Given I am not logged in
    When I open the admin URL "<path>" directly
    Then I should be on the login page

    Examples:
      | path                      |
      | /payments                 |
      | /configuration            |
      | /user_controls            |

  @acc2faValid @happy @added
  Scenario: Login with the correct 2FA code opens the dashboard
    Given I am not logged in
    When I log in with valid credentials
    And I enter the 2FA code sent to the user
    Then I should see the payments dashboard

  @acc2faInvalid @negative @added
  Scenario Outline: Login with a wrong 2FA code is rejected
    Given I am not logged in
    When I log in with valid credentials
    And I enter the 2FA code "<code>"
    Then I should see "<message>"
    And I should still be on the login page

    Examples:
      | code   | message                        |
      | 000000 | Verification code is invalid   |
      | 123    | Verification code is required  |

  @accTimeout @security @added
  Scenario: An idle session warns the user and then logs out
    Given the session is ready
    When I stay idle for the portal idle timeout
    Then I should see the idle timeout dialog with a countdown
    When the countdown ends
    Then I should be on the login page
