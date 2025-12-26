@smokeTest
Feature: Todo API Tests - GET Operations

  Background:
    * url baseUrl
    * configure headers = { 'Content-Type': 'application/json', 'Accept': 'application/json' }

  Scenario: Get all todos
    Given path 'todos'
    When method GET
    Then status 200
    And match response == '#[200]'
    And match each response contains { userId: '#number', id: '#number', title: '#string', completed: '#boolean' }

  Scenario: Get a specific todo by ID
    Given path 'todos', 1
    When method GET
    Then status 200
    And match response == { userId: 1, id: 1, title: '#string', completed: '#boolean' }

  Scenario: Get completed todos
    Given path 'todos'
    And param completed = true
    When method GET
    Then status 200
    And match each response contains { completed: true }

  Scenario: Get incomplete todos
    Given path 'todos'
    And param completed = false
    When method GET
    Then status 200
    And match each response contains { completed: false }

  Scenario: Get todos for a specific user
    Given path 'todos'
    And param userId = 1
    When method GET
    Then status 200
    And match each response contains { userId: 1 }
    And def todoCount = response.length
    And assert todoCount > 0

  Scenario: Validate todo response schema
    Given path 'todos', 5
    When method GET
    Then status 200
    And match response ==
      """
      {
        userId: '#number',
        id: 5,
        title: '#string',
        completed: '#boolean'
      }
      """

  Scenario: Get non-existent todo returns 404
    Given path 'todos', 99999
    When method GET
    Then status 404

  Scenario: Count todos per user
    Given path 'todos'
    And param userId = 2
    When method GET
    Then status 200
    And def userTodos = response.length
    And assert userTodos > 0
    And karate.log('User 2 has', userTodos, 'todos')
