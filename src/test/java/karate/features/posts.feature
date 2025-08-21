Feature: Posts API Tests

Background:
    * url 'https://jsonplaceholder.typicode.com'
    * def postSchema = 
    """
    {
        "id": "#number",
        "title": "#string",
        "body": "#string",
        "userId": "#number"
    }
    """

Scenario: Get all posts
    Given path '/posts'
    When method GET
    Then status 200
    And match response[*] contains postSchema
    And match response[*].id contains [1, 2, 3, 4, 5]

Scenario: Get post by ID
    Given path '/posts', 1
    When method GET
    Then status 200
    And match response contains postSchema
    And match response.id == 1
    And match response.userId == 1

Scenario: Get posts by user ID
    Given path '/posts'
    And param userId = 1
    When method GET
    Then status 200
    And match response[*] contains postSchema
    And match response[*].userId contains 1

Scenario: Create new post
    Given path '/posts'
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
    And match response contains { id: '#number', title: 'Test Post Title' }

Scenario: Update post
    Given path '/posts', 1
    And request 
    """
    {
        "id": 1,
        "title": "Updated Post Title",
        "body": "fawafafwafa",
        "userId": 1
    }
    """
    When method PUT
    Then status 200
    And match response.title == 'Updated Post Title'
    And print response
Scenario: Delete post
    Given path '/posts', 1
    When method DELETE
    Then status 200

Scenario: Validate post response structure
    Given path '/posts', 1
    When method GET
    Then status 200
    And match response contains { id: '#number', title: '#string', body: '#string', userId: '#number' }
