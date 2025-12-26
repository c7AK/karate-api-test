@ignore @smokeTest
Feature: Login API Tests
  # This feature is for demonstration purposes only
  # It tests authentication endpoints that don't exist on JSONPlaceholder
  # Remove @ignore tag when pointing to a real authentication API

  Background:
    * url baseUrl
    * configure headers = { 'Content-Type': 'application/json', 'Accept': 'application/json' }

  Scenario: Successful login with valid credentials
    Given path 'auth', 'login'
    And request
      """
      {
        "username": "testuser",
        "password": "testpassword123"
      }
      """
    When method POST
    Then status 200
    And match response contains { token: '#string' }
    And match response.token != null
    And match response.token != ''
    # Store token for use in other scenarios if needed
    And def authToken = response.token

  Scenario: Login with invalid credentials
    Given path 'auth', 'login'
    And request
      """
      {
        "username": "invaliduser",
        "password": "wrongpassword"
      }
      """
    When method POST
    Then status 401
    And match response contains { message: '#string' }
    And match response.message contains 'invalid' || response.message contains 'unauthorized' || response.message contains 'Invalid'

  Scenario: Login with missing username
    Given path 'auth', 'login'
    And request
      """
      {
        "password": "testpassword123"
      }
      """
    When method POST
    Then status 400
    And match response contains { message: '#string' } || response contains { error: '#string' }

  Scenario: Login with missing password
    Given path 'auth', 'login'
    And request
      """
      {
        "username": "testuser"
      }
      """
    When method POST
    Then status 400
    And match response contains { message: '#string' } || response contains { error: '#string' }

  Scenario: Login with empty credentials
    Given path 'auth', 'login'
    And request
      """
      {
        "username": "",
        "password": ""
      }
      """
    When method POST
    Then status 400
    And match response contains { message: '#string' } || response contains { error: '#string' }

  Scenario: Login with variables
    Given path 'auth', 'login'
    And def username = 'testuser'
    And def password = 'testpassword123'
    And def loginCredentials =
      """
      {
        "username": "#(username)",
        "password": "#(password)"
      }
      """
    And request loginCredentials
    When method POST
    Then status 200
    And match response contains { token: '#string' }
    And def authToken = response.token
    # Verify token is not empty
    And assert authToken.length > 0


#  https://online.macquarie.com.au/ebanking/v1/oauth2/token
#
#  access_token: "gsPUFJIORhOJkO7pj9eraQwj9BwG"
#  expires_in : "119"
#  mac_id: "64019750"
#  scope: "DEVICE_VALIDATION"
#  timestamp: "1764978964893"

