@smokeTest2
Feature: Album and Photo API Tests - GET Operations

  Background:
    * url baseUrl
    * configure headers = { 'Content-Type': 'application/json', 'Accept': 'application/json' }

  Scenario: Get all albums
    Given path 'albums'
    When method GET
    Then status 200
    And match response == '#[100]'
    And match each response contains { userId: '#number', id: '#number', title: '#string' }

  Scenario: Get a specific album by ID
    Given path 'albums', 1
    When method GET
    Then status 200
    And match response == { userId: 1, id: 1, title: '#string' }

  Scenario: Get albums for a specific user
    Given path 'albums'
    And param userId = 1
    When method GET
    Then status 200
    And match each response contains { userId: 1 }
    And def albumCount = response.length
    And assert albumCount == 10

  Scenario: Get photos for an album
    Given path 'albums', 1, 'photos'
    When method GET
    Then status 200
    And match response == '#[50]'
    And match each response contains { albumId: 1, id: '#number', title: '#string', url: '#string', thumbnailUrl: '#string' }

  Scenario: Get all photos
    Given path 'photos'
    When method GET
    Then status 200
    And match response == '#[5000]'

  Scenario: Get a specific photo by ID
    Given path 'photos', 1
    When method GET
    Then status 200
    And match response contains { albumId: '#number', id: 1, title: '#string', url: '#string', thumbnailUrl: '#string' }
    And match response.url contains 'https://via.placeholder.com'
    And match response.thumbnailUrl contains 'https://via.placeholder.com'

  Scenario: Get photos for a specific album using query param
    Given path 'photos'
    And param albumId = 2
    When method GET
    Then status 200
    And match each response contains { albumId: 2 }
    And match response == '#[50]'

  Scenario: Validate photo URL structure
    Given path 'photos', 10
    When method GET
    Then status 200
    And match response.url == '#regex https://via.placeholder.com/600/.*'
    And match response.thumbnailUrl == '#regex https://via.placeholder.com/150/.*'
