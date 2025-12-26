@smokeTest
Feature: Comment API Tests - POST Operations

  Background:
    * url baseUrl
    * configure headers = { 'Content-Type': 'application/json', 'Accept': 'application/json' }

  Scenario: Get all comments
    Given path 'comments'
    When method GET
    Then status 200
    And match response == '#[500]'
    And match each response contains { postId: '#number', id: '#number', name: '#string', email: '#string', body: '#string' }

  Scenario: Get comments for a specific post
    Given path 'comments'
    And param postId = 1
    When method GET
    Then status 200
    And match each response contains { postId: 1 }
    And def commentCount = response.length
    And assert commentCount == 5

  Scenario: Create a new comment
    Given path 'comments'
    And request
      """
      {
        "postId": 1,
        "name": "Test Comment",
        "email": "testuser@example.com",
        "body": "This is a test comment created via Karate API testing"
      }
      """
    When method POST
    Then status 201
    And match response contains { id: '#number' }
    And match response.postId == 1
    And match response.name == 'Test Comment'
    And match response.email == 'testuser@example.com'

  Scenario: Create comment with dynamic data
    Given path 'comments'
    And def timestamp = new java.util.Date().getTime()
    And def commentName = 'Dynamic Comment ' + timestamp
    And def commentBody = 'Comment body created at timestamp: ' + timestamp
    And request
      """
      {
        "postId": 2,
        "name": "#(commentName)",
        "email": "dynamic@example.com",
        "body": "#(commentBody)"
      }
      """
    When method POST
    Then status 201
    And match response.name == commentName
    And match response.body == commentBody

  Scenario: Create comment using variables from config
    Given path 'comments'
    And def userEmail = testEmail
    And request
      """
      {
        "postId": 3,
        "name": "Config Variable Comment",
        "email": "#(userEmail)",
        "body": "This comment uses email from environment config"
      }
      """
    When method POST
    Then status 201
    And match response.email == userEmail

  Scenario: Validate comment email format
    Given path 'comments', 1
    When method GET
    Then status 200
    And match response.email == '#regex .+@.+\\..+'
