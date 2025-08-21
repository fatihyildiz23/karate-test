function fn() {
    var env = karate.env || 'dev';
    var config = {
        baseUrl: 'https://jsonplaceholder.typicode.com',
        timeout: 10000,
        retry: {
            count: 3,
            interval: 1000
        }
    };
    
    if (env === 'dev') {
        config.baseUrl = 'https://jsonplaceholder.typicode.com';
        // H2 In-Memory Database for development
        config.dbUrl = 'jdbc:h2:mem:testdb;DB_CLOSE_DELAY=-1;DB_CLOSE_ON_EXIT=FALSE';
        config.dbUsername = 'sa';
        config.dbPassword = '';
        config.dbDriver = 'org.h2.Driver';
    } else if (env === 'staging') {
        config.baseUrl = 'https://staging-api.example.com';
        // PostgreSQL for staging
        config.dbUrl = 'jdbc:postgresql://localhost:5432/testdb';
        config.dbUsername = 'testuser';
        config.dbPassword = 'testpass';
        config.dbDriver = 'org.postgresql.Driver';
    } else if (env === 'prod') {
        config.baseUrl = 'https://api.example.com';
        // MySQL for production
        config.dbUrl = 'jdbc:mysql://localhost:3306/proddb';
        config.dbUsername = 'produser';
        config.dbPassword = 'prodpass';
        config.dbDriver = 'com.mysql.cj.jdbc.Driver';
    } else if (env === 'oracle') {
        config.baseUrl = 'https://api.example.com';
        // Oracle Database
        config.dbUrl = 'jdbc:oracle:thin:@localhost:1521:ORCL';
        config.dbUsername = 'system';
        config.dbPassword = 'oracle123';
        config.dbDriver = 'oracle.jdbc.driver.OracleDriver';
    } else if (env === 'mssql') {
        config.baseUrl = 'https://api.example.com';
        // Microsoft SQL Server
        config.dbUrl = 'jdbc:sqlserver://localhost:1433;databaseName=testdb;encrypt=true;trustServerCertificate=true';
        config.dbUsername = 'sa';
        config.dbPassword = 'MSSQL123!';
        config.dbDriver = 'com.microsoft.sqlserver.jdbc.SQLServerDriver';
    }
    
    // Common headers
    config.headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json'
    };
    
    // Authentication (if needed)
    config.auth = {
        username: 'testuser',
        password: 'testpass'
    };
    
    // Logging configuration
    karate.configure('logPrettyRequest', true);
    karate.configure('logPrettyResponse', true);
    
    // SSL configuration
    karate.configure('ssl', true);
    
    // HTTP client configuration
    karate.configure('connectTimeout', 10000);
    karate.configure('readTimeout', 10000);
    
    return config;
}
