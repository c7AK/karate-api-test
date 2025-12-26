@smokeTest
Feature: PUT and PATCH API Tests

  Background:
    * url baseUrl
    * configure headers = { 'Content-Type': 'application/json', 'Accept': 'application/json' }

  # PUT Tests - Full resource update

  Scenario: Update a post using PUT
    Given path 'posts', 1
    And request
      """
      {
        "id": 1,
        "title": "Updated Post Title",
        "body": "This is the updated post body content",
        "userId": 1
      }
      """
    When method PUT
    Then status 200
    And match response.id == 1
    And match response.title == 'Updated Post Title'
    And match response.body == 'This is the updated post body content'
    And match response.userId == 1

  Scenario: Update a user using PUT
    Given path 'users', 1
    And request
      """
      {
        "id": 1,
        "name": "Updated User Name",
        "username": "updateduser",
        "email": "updated@example.com",
        "phone": "1-234-567-8900",
        "website": "updatedwebsite.com",
        "address": {
          "street": "Updated Street",
          "suite": "Suite 100",
          "city": "Updated City",
          "zipcode": "12345",
          "geo": {
            "lat": "-37.3159",
            "lng": "81.1496"
          }
        },
        "company": {
          "name": "Updated Company",
          "catchPhrase": "Updated catchphrase",
          "bs": "updated bs"
        }
      }
      """
    When method PUT
    Then status 200
    And match response.name == 'Updated User Name'
    And match response.email == 'updated@example.com'

  Scenario: Update a todo using PUT
    Given path 'todos', 1
    And request
      """
      {
        "userId": 1,
        "id": 1,
        "title": "Updated Todo Title",
        "completed": true
      }
      """
    When method PUT
    Then status 200
    And match response.title == 'Updated Todo Title'
    And match response.completed == true

  Scenario: Update a comment using PUT
    Given path 'comments', 1
    And request
      """
      {
        "postId": 1,
        "id": 1,
        "name": "Updated Comment Name",
        "email": "updated-comment@example.com",
        "body": "This comment has been updated"
      }
      """
    When method PUT
    Then status 200
    And match response.name == 'Updated Comment Name'
    And match response.email == 'updated-comment@example.com'

  # PATCH Tests - Partial resource update

  Scenario: Partially update a post using PATCH
    Given path 'posts', 1
    And request
      """
      {
        "title": "Patched Title Only"
      }
      """
    When method PATCH
    Then status 200
    And match response.title == 'Patched Title Only'
    And match response.id == 1

  Scenario: Partially update a user email using PATCH
    Given path 'users', 1
    And request
      """
      {
        "email": "patched-email@example.com"
      }
      """
    When method PATCH
    Then status 200
    And match response.email == 'patched-email@example.com'
    And match response.id == 1

  Scenario: Mark todo as completed using PATCH
    Given path 'todos', 1
    And request
      """
      {
        "completed": true
      }
      """
    When method PATCH
    Then status 200
    And match response.completed == true

  Scenario: Update multiple fields using PATCH
    Given path 'posts', 5
    And request
      """
      {
        "title": "Multi-field Patch Title",
        "body": "Multi-field Patch Body"
      }
      """
    When method PATCH
    Then status 200
    And match response.title == 'Multi-field Patch Title'
    And match response.body == 'Multi-field Patch Body'

  Scenario: Update with dynamic data using PUT
    Given path 'posts', 1
    And def dynamicTitle = 'Dynamic Update ' + Math.floor(Math.random() * 1000)
    And def dynamicBody = 'Updated at: ' + new java.util.Date().toString()
    And request
      """
      {
        "id": 1,
        "title": "#(dynamicTitle)",
        "body": "#(dynamicBody)",
        "userId": 1
      }
      """
    When method PUT
    Then status 200
    And match response.title == dynamicTitle
    And match response.body == dynamicBody

  Scenario: Update using environment config values
    Given path 'posts', 1
    And def userId = defaultUserId
    And request
      """
      {
        "id": 1,
        "title": "Config User Update",
        "body": "Updated using config userId",
        "userId": #(userId)
      }
      """
    When method PUT
    Then status 200
    And match response.userId == userId
