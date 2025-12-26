@smokeTest
Feature: DELETE API Tests

  Background:
    * url baseUrl
    * configure headers = { 'Content-Type': 'application/json', 'Accept': 'application/json' }

  Scenario: Delete a post
    Given path 'posts', 1
    When method DELETE
    Then status 200
    And match response == {}

  Scenario: Delete a comment
    Given path 'comments', 1
    When method DELETE
    Then status 200
    And match response == {}

  Scenario: Delete a user
    Given path 'users', 1
    When method DELETE
    Then status 200
    And match response == {}

  Scenario: Delete a todo
    Given path 'todos', 1
    When method DELETE
    Then status 200
    And match response == {}

  Scenario: Delete an album
    Given path 'albums', 1
    When method DELETE
    Then status 200
    And match response == {}

  Scenario: Delete a photo
    Given path 'photos', 1
    When method DELETE
    Then status 200
    And match response == {}

  Scenario: Create and then delete a post
    # First create a post
    Given path 'posts'
    And request
      """
      {
        "title": "Post to be deleted",
        "body": "This post will be deleted after creation",
        "userId": 1
      }
      """
    When method POST
    Then status 201
    And def createdPostId = response.id

    # Now delete the created post
    Given path 'posts', createdPostId
    When method DELETE
    Then status 200
    And match response == {}

  Scenario: Delete multiple resources in sequence
    # Delete post
    Given path 'posts', 5
    When method DELETE
    Then status 200
    And match response == {}

    # Delete comment
    Given path 'comments', 10
    When method DELETE
    Then status 200
    And match response == {}

    # Delete todo
    Given path 'todos', 15
    When method DELETE
    Then status 200
    And match response == {}

  Scenario: Verify resource after deletion attempt
    # Delete the post
    Given path 'posts', 2
    When method DELETE
    Then status 200

    # Note: JSONPlaceholder is a fake API, so the resource will still exist
    # In a real API, this would return 404
    Given path 'posts', 2
    When method GET
    Then status 200
