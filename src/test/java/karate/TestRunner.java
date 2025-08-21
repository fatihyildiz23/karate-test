package karate;

import com.intuit.karate.junit5.Karate;

public class TestRunner {
    
    @Karate.Test
    Karate testAll() {
        return Karate.run().relativeTo(getClass());
    }
    
    @Karate.Test
    Karate testUsers() {
        return Karate.run("classpath:karate/features/users.feature").relativeTo(getClass());
    }
    
    @Karate.Test
    Karate testPosts() {
        return Karate.run("classpath:karate/features/posts.feature").relativeTo(getClass());
    }
    
    @Karate.Test
    Karate testDatabase() {
        return Karate.run("classpath:karate/features/database.feature").relativeTo(getClass());
    }
    
    @Karate.Test
    Karate testApiDbIntegration() {
        return Karate.run("classpath:karate/features/api-db-integration.feature").relativeTo(getClass());
    }
    
    @Karate.Test
    Karate testOracleDatabase() {
        return Karate.run("classpath:karate/features/oracle-database.feature").relativeTo(getClass());
    }
    
    @Karate.Test
    Karate testMSSQLDatabase() {
        return Karate.run("classpath:karate/features/mssql-database.feature").relativeTo(getClass());
    }
    
    @Karate.Test
    Karate testDbReadExamples() {
        return Karate.run("classpath:karate/features/db-read-examples.feature").relativeTo(getClass());
    }
}
