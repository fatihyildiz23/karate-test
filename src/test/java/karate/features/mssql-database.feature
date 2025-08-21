Feature: Microsoft SQL Server Database Operations

Background:
    * def dbConfig = 
    """
    {
        url: karate.properties['dbUrl'] || 'jdbc:sqlserver://localhost:1433;databaseName=testdb;encrypt=true;trustServerCertificate=true',
        username: karate.properties['dbUsername'] || 'sa',
        password: karate.properties['dbPassword'] || 'MSSQL123!',
        driver: karate.properties['dbDriver'] || 'com.microsoft.sqlserver.jdbc.SQLServerDriver'
    }
    """
    
    * def initMSSQLDatabase = 
    """
    function() {
        var db = karate.configure('db', dbConfig);
        
        // Create tables for testing (MSSQL syntax)
        db.execute("""
            CREATE TABLE users (
                id INT IDENTITY(1,1) PRIMARY KEY,
                name NVARCHAR(100) NOT NULL,
                email NVARCHAR(100) UNIQUE NOT NULL,
                username NVARCHAR(50) UNIQUE NOT NULL,
                created_at DATETIME2 DEFAULT GETDATE()
            )
        """);
        
        db.execute("""
            CREATE TABLE posts (
                id INT IDENTITY(1,1) PRIMARY KEY,
                title NVARCHAR(200) NOT NULL,
                body NVARCHAR(MAX),
                user_id INT,
                created_at DATETIME2 DEFAULT GETDATE(),
                CONSTRAINT fk_posts_user FOREIGN KEY (user_id) REFERENCES users(id)
            )
        """);
        
        // Insert test data
        db.execute("""
            INSERT INTO users (name, email, username) VALUES 
            ('MSSQL User 1', 'mssql1@example.com', 'mssqluser1')
        """);
        
        db.execute("""
            INSERT INTO users (name, email, username) VALUES 
            ('MSSQL User 2', 'mssql2@example.com', 'mssqluser2')
        """);
        
        db.execute("""
            INSERT INTO posts (title, body, user_id) VALUES 
            ('MSSQL Post 1', 'This is MSSQL test post 1', 1)
        """);
        
        db.execute("""
            INSERT INTO posts (title, body, user_id) VALUES 
            ('MSSQL Post 2', 'This is MSSQL test post 2', 1)
        """);
        
        return db;
    }
    """
    
    * def cleanupMSSQLDatabase = 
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
        var result = db.insert("""
            INSERT INTO users (name, email, username) 
            VALUES (?, ?, ?)
        """, [name, email, username]);
        return result;
    }
    """
    
    * def updateUser = 
    """
    function(userId, name, email) {
        var db = karate.configure('db', dbConfig);
        var result = db.update("""
            UPDATE users SET name = ?, email = ? 
            WHERE id = ?
        """, [name, email, userId]);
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

Scenario: Initialize MSSQL database and verify setup
    * def db = call initMSSQLDatabase
    * def userCount = call countUsers
    * print 'MSSQL database initialized with', userCount, 'users'
    * match userCount > 0

Scenario: Get user from MSSQL database by ID
    * def user = call getUserById 1
    * print 'User from MSSQL DB:', user
    * match user[0].name == 'MSSQL User 1'
    * match user[0].email == 'mssql1@example.com'

Scenario: Get posts by user ID from MSSQL database
    * def posts = call getPostsByUserId 1
    * print 'Posts from MSSQL DB:', posts
    * match posts[*].user_id contains 1
    * match posts.length > 0

Scenario: Create new user in MSSQL database
    * def newUser = call createUser 'New MSSQL User', 'newmssql@example.com', 'newmssqluser'
    * print 'New MSSQL user created:', newUser
    * def userCount = call countUsers
    * match userCount > 2

Scenario: Update user in MSSQL database
    * def updateResult = call updateUser 1, 'Updated MSSQL User', 'updatedmssql@example.com'
    * print 'MSSQL update result:', updateResult
    * def updatedUser = call getUserById 1
    * match updatedUser[0].name == 'Updated MSSQL User'
    * match updatedUser[0].email == 'updatedmssql@example.com'

Scenario: Delete user from MSSQL database
    * def deleteResult = call deleteUser 2
    * print 'MSSQL delete result:', deleteResult
    * def userCount = call countUsers
    * match userCount == 1

Scenario: MSSQL specific operations
    * def db = karate.configure('db', dbConfig)
    
    # Test MSSQL identity
    * def identityResult = db.read("SELECT SCOPE_IDENTITY() as last_id")
    * print 'MSSQL identity result:', identityResult
    
    # Test MSSQL date functions
    * def dateResult = db.read("SELECT GETDATE(), GETUTCDATE(), SYSDATETIME()")
    * print 'MSSQL date result:', dateResult
    
    # Test MSSQL string functions
    * def stringResult = db.read("SELECT UPPER('hello'), LOWER('WORLD'), LEN('test')")
    * print 'MSSQL string result:', stringResult
    
    # Test MSSQL NVARCHAR operations
    * def nvarcharResult = db.read("SELECT title, body FROM posts WHERE id = 1")
    * print 'MSSQL NVARCHAR result:', nvarcharResult
    * match nvarcharResult[0].title == 'MSSQL Post 1'

Scenario: MSSQL stored procedure test
    * def db = karate.configure('db', dbConfig)
    
    # Create a simple stored procedure
    * db.execute("""
        CREATE PROCEDURE GetUserById
            @UserId INT
        AS
        BEGIN
            SELECT * FROM users WHERE id = @UserId
        END
    """)
    
    # Test stored procedure
    * def spResult = db.read("EXEC GetUserById @UserId = 1")
    * print 'MSSQL stored procedure result:', spResult
    * match spResult[0].name == 'MSSQL User 1'

Scenario: Cleanup MSSQL database
    * def cleanupResult = call cleanupMSSQLDatabase
    * print 'MSSQL cleanup result:', cleanupResult
    * def finalUserCount = call countUsers
    * match finalUserCount == 0
