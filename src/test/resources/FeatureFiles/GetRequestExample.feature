@smokeTest
Feature: Example GET Request Tests

  Background:
    * url baseUrl
    * configure headers = { 'Content-Type': 'application/json', 'Accept': 'application/json' }

  Scenario: Get all posts
    Given path 'posts'
    When method GET
    Then status 200
    And match response[*] contains { userId: '#number', id: '#number', title: '#string', body: '#string' }
    And def responseSize = response.length
    And assert responseSize == 100

  Scenario: Get a specific post by ID
    Given path 'posts', 1
    When method GET
    Then status 200
    And match response == { userId: 1, id: 1, title: '#string', body: '#string' }
    And match response.userId == 1
    And match response.id == 1

  Scenario: Get posts for a specific user
    Given path 'posts'
    And param userId = 1
    When method GET
    Then status 200
    And match response[*] contains { userId: '#number', id: '#number', title: '#string', body: '#string' }
    And def responseSize = response.length
    And assert responseSize > 0

  Scenario: Get comments for a post
    Given path 'posts', 1, 'comments'
    When method GET
    Then status 200
    And match response[*] contains { postId: 1, id: '#number', name: '#string', email: '#string', body: '#string' }
    And def responseSize = response.length
    And assert responseSize > 0

