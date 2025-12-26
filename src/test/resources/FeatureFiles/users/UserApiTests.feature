@smokeTest
Feature: User API Tests - GET Operations

  Background:
    * url baseUrl
    * configure headers = { 'Content-Type': 'application/json', 'Accept': 'application/json' }

  Scenario: Get all users
    Given path 'users'
    When method GET
    Then status 200
    And match response == '#[10]'
    And match each response contains { id: '#number', name: '#string', username: '#string', email: '#string' }

  Scenario: Get a specific user by ID
    Given path 'users', 1
    When method GET
    Then status 200
    And match response.id == 1
    And match response.name == '#string'
    And match response.username == '#string'
    And match response.email == '#string'
    And match response.address == '#object'
    And match response.phone == '#string'
    And match response.website == '#string'
    And match response.company == '#object'

  Scenario: Validate user address structure
    Given path 'users', 1
    When method GET
    Then status 200
    And match response.address contains { street: '#string', suite: '#string', city: '#string', zipcode: '#string' }
    And match response.address.geo contains { lat: '#string', lng: '#string' }

  Scenario: Validate user company structure
    Given path 'users', 1
    When method GET
    Then status 200
    And match response.company contains { name: '#string', catchPhrase: '#string', bs: '#string' }

  Scenario: Get user posts
    Given path 'users', 1, 'posts'
    When method GET
    Then status 200
    And match response == '#[]'
    And match each response contains { userId: 1, id: '#number', title: '#string', body: '#string' }

  Scenario: Get user albums
    Given path 'users', 1, 'albums'
    When method GET
    Then status 200
    And match response == '#[]'
    And match each response contains { userId: 1, id: '#number', title: '#string' }

  Scenario: Get user todos
    Given path 'users', 1, 'todos'
    When method GET
    Then status 200
    And match response == '#[]'
    And match each response contains { userId: 1, id: '#number', title: '#string', completed: '#boolean' }

  Scenario: Get non-existent user returns empty
    Given path 'users', 99999
    When method GET
    Then status 404

  Scenario: Filter users by username query
    Given path 'users'
    And param username = 'Bret'
    When method GET
    Then status 200
    And match response == '#[1]'
    And match response[0].username == 'Bret'

  Scenario: Filter users by email query
    Given path 'users'
    And param email = 'Sincere@april.biz'
    When method GET
    Then status 200
    And match response == '#[1]'
    And match response[0].email == 'Sincere@april.biz'
