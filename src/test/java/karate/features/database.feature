Feature: Database Operations and Utilities

Background:
    * def dbConfig = 
    """
    {
        url: karate.properties['dbUrl'] || 'jdbc:h2:mem:testdb;DB_CLOSE_DELAY=-1',
        username: karate.properties['dbUsername'] || 'sa',
        password: karate.properties['dbPassword'] || '',
        driver: karate.properties['dbDriver'] || 'org.h2.Driver'
    }
    """
    
    * def initDatabase = 
    """
    function() {
        var db = karate.configure('db', dbConfig);
        
        // Create tables for testing
        db.execute("""
            CREATE TABLE IF NOT EXISTS users (
                id INT PRIMARY KEY AUTO_INCREMENT,
                name VARCHAR(100) NOT NULL,
                email VARCHAR(100) UNIQUE NOT NULL,
                username VARCHAR(50) UNIQUE NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """);
        
        db.execute("""
            CREATE TABLE IF NOT EXISTS posts (
                id INT PRIMARY KEY AUTO_INCREMENT,
                title VARCHAR(200) NOT NULL,
                body TEXT,
                user_id INT,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (user_id) REFERENCES users(id)
            )
        """);
        
        // Insert test data
        db.execute("""
            INSERT INTO users (name, email, username) VALUES 
            ('Test User 1', 'test1@example.com', 'testuser1'),
            ('Test User 2', 'test2@example.com', 'testuser2'),
            ('Test User 3', 'test3@example.com', 'testuser3')
            ON DUPLICATE KEY UPDATE name = VALUES(name)
        """);
        
        db.execute("""
            INSERT INTO posts (title, body, user_id) VALUES 
            ('Test Post 1', 'This is test post 1', 1),
            ('Test Post 2', 'This is test post 2', 1),
            ('Test Post 3', 'This is test post 3', 2)
            ON DUPLICATE KEY UPDATE title = VALUES(title)
        """);
        
        return db;
    }
    """
    
    * def cleanupDatabase = 
    """
    function() {
        var db = karate.configure('db', dbConfig);
        db.execute("DELETE FROM posts");
        db.execute("DELETE FROM users");
        return true;
    }
    """
    
    * def getUserById = 
    """
    function(userId) {
        var db = karate.configure('db', dbConfig);
        var result = db.read("SELECT * FROM users WHERE id = ?", [userId]);
        return result;
    }
    """
    
    * def getPostsByUserId = 
    """
    function(userId) {
        var db = karate.configure('db', dbConfig);
        var result = db.read("SELECT * FROM posts WHERE user_id = ?", [userId]);
        return result;
    }
    """
    
    * def createUser = 
    """
    function(name, email, username) {
        var db = karate.configure('db', dbConfig);
        var result = db.insert("INSERT INTO users (name, email, username) VALUES (?, ?, ?)", [name, email, username]);
        return result;
    }
    """
    
    * def updateUser = 
    """
    function(userId, name, email) {
        var db = karate.configure('db', dbConfig);
        var result = db.update("UPDATE users SET name = ?, email = ? WHERE id = ?", [name, email, userId]);
        return result;
    }
    """
    
    * def deleteUser = 
    """
    function(userId) {
        var db = karate.configure('db', dbConfig);
        var result = db.delete("DELETE FROM users WHERE id = ?", [userId]);
        return result;
    }
    """
    
    * def countUsers = 
    """
    function() {
        var db = karate.configure('db', dbConfig);
        var result = db.read("SELECT COUNT(*) as count FROM users");
        return result[0].count;
    }
    """

Scenario: Initialize database and verify setup
    * def db = call initDatabase
    * def userCount = call countUsers
    * print 'Database initialized with', userCount, 'users'
    * match userCount > 0

Scenario: Get user from database by ID
    * def user = call getUserById 1
    * print 'User from DB:', user
    * match user[0].name == 'Test User 1'
    * match user[0].email == 'test1@example.com'

Scenario: Get posts by user ID from database
    * def posts = call getPostsByUserId 1
    * print 'Posts from DB:', posts
    * match posts[*].user_id contains 1
    * match posts.length > 0

Scenario: Create new user in database
    * def newUser = call createUser 'New Test User', 'newuser@example.com', 'newtestuser'
    * print 'New user created:', newUser
    * def userCount = call countUsers
    * match userCount > 3

Scenario: Update user in database
    * def updateResult = call updateUser 1, 'Updated Test User', 'updated@example.com'
    * print 'Update result:', updateResult
    * def updatedUser = call getUserById 1
    * match updatedUser[0].name == 'Updated Test User'
    * match updatedUser[0].email == 'updated@example.com'

Scenario: Delete user from database
    * def deleteResult = call deleteUser 3
    * print 'Delete result:', deleteResult
    * def userCount = call countUsers
    * match userCount == 2

Scenario: Cleanup database
    * def cleanupResult = call cleanupDatabase
    * print 'Cleanup result:', cleanupResult
    * def finalUserCount = call countUsers
    * match finalUserCount == 0
