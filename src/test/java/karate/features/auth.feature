Feature: Authentication API Tests

Background:
    * url 'https://jsonplaceholder.typicode.com'
    * def authToken = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiaWF0IjoxNTE2MjM5MDIyfQ.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c'

Scenario: Test with Bearer token
    * header Authorization = 'Bearer ' + authToken
    Given path '/users', 1
    When method GET
    Then status 200
    And match response contains { id: '#number' }

Scenario: Test without authentication
    Given path '/users', 1
    When method GET
    Then status 200
    # JSONPlaceholder doesn't require authentication, but this shows how to test both cases

Scenario: Test with custom headers
    * header X-Custom-Header = 'test-value'
    * header Content-Type = 'application/json'
    Given path '/users', 1
    When method GET
    Then status 200
    And match response contains { id: '#number' }

Scenario: Test response headers
    Given path '/users', 1
    When method GET
    Then status 200
    And match responseHeaders['content-type'] contains 'application/json'
