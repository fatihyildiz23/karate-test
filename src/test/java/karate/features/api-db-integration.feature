Feature: API and Database Integration Tests

Background:
    * url 'https://jsonplaceholder.typicode.com'
    * def dbConfig = 
    """
    {
        url: karate.properties['dbUrl'] || 'jdbc:h2:mem:testdb;DB_CLOSE_DELAY=-1',
        username: karate.properties['dbUsername'] || 'sa',
        password: karate.properties['dbPassword'] || '',
        driver: karate.properties['dbDriver'] || 'org.h2.Driver'
    }
    """
    
    * def initTestData = 
    """
    function() {
        var db = karate.configure('db', dbConfig);
        
        // Create test tables
        db.execute("""
            CREATE TABLE IF NOT EXISTS users (
                id INT PRIMARY KEY AUTO_INCREMENT,
                name VARCHAR(100) NOT NULL,
                email VARCHAR(100) UNIQUE NOT NULL,
                username VARCHAR(50) UNIQUE NOT NULL,
                external_id INT,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """);
        
        db.execute("""
            CREATE TABLE IF NOT EXISTS posts (
                id INT PRIMARY KEY AUTO_INCREMENT,
                title VARCHAR(200) NOT NULL,
                body TEXT,
                user_id INT,
                external_id INT,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (user_id) REFERENCES users(id)
            )
        """);
        
        // Clear existing data
        db.execute("DELETE FROM posts");
        db.execute("DELETE FROM users");
        
        return db;
    }
    """
    
    * def verifyUserInDatabase = 
    """
    function(externalId, expectedName, expectedEmail) {
        var db = karate.configure('db', dbConfig);
        var result = db.read("SELECT * FROM users WHERE external_id = ?", [externalId]);
        
        if (result.length > 0) {
            var user = result[0];
            if (user.name == expectedName && user.email == expectedEmail) {
                return true;
            }
        }
        return false;
    }
    """
    
    * def verifyPostInDatabase = 
    """
    function(externalId, expectedTitle, expectedUserId) {
        var db = karate.configure('db', dbConfig);
        var result = db.read("SELECT * FROM posts WHERE external_id = ?", [externalId]);
        
        if (result.length > 0) {
            var post = result[0];
            if (post.title == expectedTitle && post.user_id == expectedUserId) {
                return true;
            }
        }
        return false;
    }
    """
    
    * def syncUserToDatabase = 
    """
    function(userData) {
        var db = karate.configure('db', dbConfig);
        var result = db.insert("""
            INSERT INTO users (name, email, username, external_id) 
            VALUES (?, ?, ?, ?)
        """, [userData.name, userData.email, userData.username, userData.id]);
        return result;
    }
    """
    
    * def syncPostToDatabase = 
    """
    function(postData, userId) {
        var db = karate.configure('db', dbConfig);
        var result = db.insert("""
            INSERT INTO posts (title, body, user_id, external_id) 
            VALUES (?, ?, ?, ?)
        """, [postData.title, postData.body, userId, postData.id]);
        return result;
    }
    """

Scenario: Get user from API and verify in database
    * def db = call initTestData
    
    # Get user from API
    Given path '/users', 1
    When method GET
    Then status 200
    And match response contains { id: '#number', name: '#string', email: '#string' }
    
    # Store user data
    * def apiUser = response
    * print 'API User:', apiUser
    
    # Sync to database
    * def syncResult = call syncUserToDatabase apiUser
    * print 'Sync result:', syncResult
    
    # Verify in database
    * def dbVerification = call verifyUserInDatabase apiUser.id, apiUser.name, apiUser.email
    * print 'Database verification:', dbVerification
    * match dbVerification == true

Scenario: Create user via API and verify database consistency
    * def db = call initTestData
    
    # Create user via API
    Given path '/users'
    And request 
    """
    {
        "name": "API Test User",
        "email": "apitest@example.com",
        "username": "apitestuser"
    }
    """
    When method POST
    Then status 201
    And match response contains { id: '#number', name: 'API Test User' }
    
    # Store created user data
    * def createdUser = response
    * print 'Created user:', createdUser
    
    # Sync to database
    * def syncResult = call syncUserToDatabase createdUser
    * print 'Sync result:', syncResult
    
    # Verify in database
    * def dbVerification = call verifyUserInDatabase createdUser.id, createdUser.name, createdUser.email
    * print 'Database verification:', dbVerification
    * match dbVerification == true

Scenario: Get posts by user and verify database consistency
    * def db = call initTestData
    
    # First, get user from API and sync to DB
    Given path '/users', 1
    When method GET
    Then status 200
    * def apiUser = response
    * def syncUserResult = call syncUserToDatabase apiUser
    
    # Get posts by user ID from API
    Given path '/posts'
    And param userId = 1
    When method GET
    Then status 200
    And match response[*] contains { id: '#number', title: '#string', body: '#string', userId: '#number' }
    
    # Store posts data
    * def apiPosts = response
    * print 'API Posts:', apiPosts
    
    # Sync posts to database
    * def syncPostsResults = []
    * def syncPost = function(post) { 
        var result = call syncPostToDatabase post apiUser.id
        syncPostsResults.add(result)
    }
    * eval for (var i = 0; i < apiPosts.length; i++) syncPost(apiPosts[i])
    * print 'Sync posts results:', syncPostsResults
    
    # Verify posts in database
    * def verifyPost = function(post) {
        var result = call verifyPostInDatabase post.id, post.title, apiUser.id
        return result
    }
    * def verificationResults = []
    * eval for (var i = 0; i < apiPosts.length; i++) verificationResults.add(verifyPost(apiPosts[i]))
    * print 'Verification results:', verificationResults
    * match verificationResults[*] == true

Scenario: Update user via API and verify database update
    * def db = call initTestData
    
    # First, get and sync user
    Given path '/users', 1
    When method GET
    Then status 200
    * def originalUser = response
    * def syncUserResult = call syncUserToDatabase originalUser
    
    # Update user via API
    Given path '/users', 1
    And request 
    """
    {
        "id": 1,
        "name": "Updated API User",
        "email": "updatedapi@example.com",
        "username": "updatedapiuser"
    }
    """
    When method PUT
    Then status 200
    And match response.name == 'Updated API User'
    
    # Store updated user data
    * def updatedUser = response
    * print 'Updated user:', updatedUser
    
    # Update in database
    * def db = karate.configure('db', dbConfig)
    * def updateResult = db.update("""
        UPDATE users SET name = ?, email = ?, username = ? 
        WHERE external_id = ?
    """, [updatedUser.name, updatedUser.email, updatedUser.username, updatedUser.id])
    * print 'Database update result:', updateResult
    
    # Verify in database
    * def dbVerification = call verifyUserInDatabase updatedUser.id, updatedUser.name, updatedUser.email
    * print 'Database verification:', dbVerification
    * match dbVerification == true

Scenario: Delete user and verify database cleanup
    * def db = call initTestData
    
    # First, create and sync user
    Given path '/users'
    And request 
    """
    {
        "name": "User to Delete",
        "email": "delete@example.com",
        "username": "usertodelete"
    }
    """
    When method POST
    Then status 201
    * def userToDelete = response
    * def syncUserResult = call syncUserToDatabase userToDelete
    
    # Verify user exists in database
    * def initialVerification = call verifyUserInDatabase userToDelete.id, userToDelete.name, userToDelete.email
    * match initialVerification == true
    
    # Delete user via API
    Given path '/users', userToDelete.id
    When method DELETE
    Then status 200
    
    # Remove from database
    * def db = karate.configure('db', dbConfig)
    * def deleteResult = db.delete("DELETE FROM users WHERE external_id = ?", [userToDelete.id])
    * print 'Database delete result:', deleteResult
    
    # Verify user is removed from database
    * def finalVerification = call verifyUserInDatabase userToDelete.id, userToDelete.name, userToDelete.email
    * print 'Final verification:', finalVerification
    * match finalVerification == false
