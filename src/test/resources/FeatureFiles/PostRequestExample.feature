@smokeTest
Feature: Example POST Request Tests

  Background:
    * url baseUrl
    * configure headers = { 'Content-Type': 'application/json', 'Accept': 'application/json' }

  Scenario: Create a new post
    Given path 'posts'
    And request
      """
      {
        "title": "Test Post Title",
        "body": "This is a test post body content",
        "userId": 1
      }
      """
    When method POST
    Then status 201
    And match response == { id: '#number', title: '#string', body: '#string', userId: '#number' }
    And match response.title == 'Test Post Title'
    And match response.body == 'This is a test post body content'
    And match response.userId == 1
    And assert response.id > 0

  Scenario: Create a new post with dynamic data
    Given path 'posts'
    And def randomTitle = 'Dynamic Post Title ' + Math.random()
    And def randomBody = 'This is a dynamically generated post body with timestamp: ' + new java.util.Date().getTime()
    And def requestBody =
      """
      {
        "title": "#(randomTitle)",
        "body": "#(randomBody)",
        "userId": 1
      }
      """
    And request requestBody
    When method POST
    Then status 201
    And match response == { id: '#number', title: '#string', body: '#string', userId: '#number' }
    And match response.userId == 1

  Scenario: Create a new post with variables
    Given path 'posts'
    And def postTitle = 'Karate API Test Post'
    And def postBody = 'This post was created using Karate framework'
    And def userId = 1
    And request
      """
      {
        "title": "#(postTitle)",
        "body": "#(postBody)",
        "userId": #(userId)
      }
      """
    When method POST
    Then status 201
    And match response.title == postTitle
    And match response.body == postBody
    And match response.userId == userId

  Scenario: Create a new post and validate response structure
    Given path 'posts'
    And request
      """
      {
        "title": "API Testing with Karate",
        "body": "Karate is a powerful API testing framework",
        "userId": 1
      }
      """
    When method POST
    Then status 201
    And match response contains { id: '#number' }
    And match response contains { title: '#string' }
    And match response contains { body: '#string' }
    And match response contains { userId: '#number' }
    And assert response.id != null
    And assert response.title != null
    And assert response.body != null

