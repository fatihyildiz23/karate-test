Feature: Users API Tests

Background:
    * url 'https://jsonplaceholder.typicode.com'
    * def userSchema = 
    """
    {
        "id": "#number",
        "name": "#string",
        "username": "#string",
        "email": "#string",
        "address": {
            "street": "#string",
            "suite": "#string",
            "city": "#string",
            "zipcode": "#string",
            "geo": {
                "lat": "#string",
                "lng": "#string"
            }
        },
        "phone": "#string",
        "website": "#string",
        "company": {
            "name": "#string",
            "catchPhrase": "#string",
            "bs": "#string"
        }
    }
    """

Scenario: Get all users
    Given path '/users'
    When method GET
    Then status 200
    And match response[*] contains userSchema
    And match response[*].id contains [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
    Then print response

Scenario: Get user by ID
    Given path '/users', 1
    When method GET
    Then status 200
    And match response contains userSchema
    And match response.id == 1
    And match response.name == 'Leanne Graham'

Scenario: Create new user
    Given path '/users'
    And request 
    """
    {
        "name": "Test User",
        "username": "testuser",
        "email": "test@example.com",
        "address": {
            "street": "Test Street",
            "suite": "Apt. 1",
            "city": "Test City",
            "zipcode": "12345",
            "geo": {
                "lat": "-37.3159",
                "lng": "81.1496"
            }
        },
        "phone": "1-770-736-8031 x56442",
        "website": "test.org",
        "company": {
            "name": "Test Company",
            "catchPhrase": "Test catch phrase",
            "bs": "test bs"
        }
    }
    """
    When method POST
    Then status 201
    And match response contains { id: '#number', name: 'Test User' }

Scenario: Update user
    Given path '/users', 1
    And request 
    """
    {
        "id": 1,
        "name": "Updated User",
        "username": "updateduser",
        "email": "updated@example.com"
    }
    """
    When method PUT
    Then status 200
    And match response.name == 'Updated User'

Scenario: Delete user
    Given path '/users', 1
    When method DELETE
    Then status 200
