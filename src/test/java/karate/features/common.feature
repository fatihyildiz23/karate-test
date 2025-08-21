Feature: Common Functions and Utilities

Background:
    * def generateRandomId = function() { return Math.floor(Math.random() * 1000) + 1 }
    * def generateRandomEmail = function() { return 'test' + Math.floor(Math.random() * 1000) + '@example.com' }
    * def generateRandomName = function() { return 'Test User ' + Math.floor(Math.random() * 1000) }
    
    * def validateResponseSchema = 
    """
    function(response, schema) {
        if (!response) {
            throw new Error('Response is null or undefined');
        }
        if (!schema) {
            throw new Error('Schema is null or undefined');
        }
        // Basic validation - in real scenarios you might want more sophisticated validation
        return true;
    }
    """
    
    * def logResponse = 
    """
    function(response) {
        print('Response:', JSON.stringify(response, null, 2));
        return response;
    }
    """

Scenario: Test common functions
    * def randomId = call generateRandomId
    * def randomEmail = call generateRandomEmail
    * def randomName = call generateRandomName
    
    * print 'Random ID:', randomId
    * print 'Random Email:', randomEmail
    * print 'Random Name:', randomName
    
    * match randomId > 0
    * match randomId <= 1000
    * match randomEmail contains '@example.com'
    * match randomName contains 'Test User'
