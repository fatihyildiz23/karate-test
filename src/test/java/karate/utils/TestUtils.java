package karate.utils;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.nio.file.Files;
import java.nio.file.Paths;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.Map;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class TestUtils {
    
    private static final Logger logger = LoggerFactory.getLogger(TestUtils.class);
    
    /**
     * Generate timestamp for unique identifiers
     */
    public static String generateTimestamp() {
        return LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyyMMdd_HHmmss"));
    }
    
    /**
     * Save response to file for debugging
     */
    public static void saveResponseToFile(String response, String filename) {
        try {
            String timestamp = generateTimestamp();
            String filePath = "target/karate-reports/" + timestamp + "_" + filename + ".json";
            Files.write(Paths.get(filePath), response.getBytes());
            logger.info("Response saved to: {}", filePath);
        } catch (Exception e) {
            logger.error("Error saving response to file", e);
        }
    }
    
    /**
     * Validate JSON schema
     */
    public static boolean validateJsonSchema(String json, String schema) {
        try {
            // Basic JSON validation - you can enhance this with JSON Schema validation library
            return json != null && !json.trim().isEmpty();
        } catch (Exception e) {
            logger.error("JSON validation failed", e);
            return false;
        }
    }
    
    /**
     * Generate test data
     */
    public static Map<String, Object> generateTestData() {
        Map<String, Object> data = new HashMap<>();
        data.put("userId", (int) (Math.random() * 100) + 1);
        data.put("title", "Test Title " + generateTimestamp());
        data.put("body", "Test Body " + generateTimestamp());
        data.put("email", "test" + generateTimestamp() + "@example.com");
        return data;
    }
    
    /**
     * Log request details
     */
    public static void logRequest(String url, String method, Map<String, String> headers, String body) {
        logger.info("Request URL: {}", url);
        logger.info("Request Method: {}", method);
        logger.info("Request Headers: {}", headers);
        if (body != null) {
            logger.info("Request Body: {}", body);
        }
    }
    
    /**
     * Log response details
     */
    public static void logResponse(int status, Map<String, String> headers, String body) {
        logger.info("Response Status: {}", status);
        logger.info("Response Headers: {}", headers);
        if (body != null) {
            logger.info("Response Body: {}", body);
        }
    }
    
    /**
     * Database utility methods
     */
    public static Connection getDatabaseConnection(String url, String username, String password, String driver) {
        try {
            Class.forName(driver);
            return DriverManager.getConnection(url, username, password);
        } catch (ClassNotFoundException | SQLException e) {
            logger.error("Error connecting to database", e);
            throw new RuntimeException("Database connection failed", e);
        }
    }
    
    /**
     * Execute query and return results as List of Maps
     */
    public static List<Map<String, Object>> executeQuery(Connection connection, String sql, Object... params) {
        List<Map<String, Object>> results = new ArrayList<>();
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) {
                stmt.setObject(i + 1, params[i]);
            }
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    for (int i = 1; i <= rs.getMetaData().getColumnCount(); i++) {
                        row.put(rs.getMetaData().getColumnName(i), rs.getObject(i));
                    }
                    results.add(row);
                }
            }
        } catch (SQLException e) {
            logger.error("Error executing query", e);
            throw new RuntimeException("Query execution failed", e);
        }
        return results;
    }
    
    /**
     * Execute update statement
     */
    public static int executeUpdate(Connection connection, String sql, Object... params) {
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) {
                stmt.setObject(i + 1, params[i]);
            }
            return stmt.executeUpdate();
        } catch (SQLException e) {
            logger.error("Error executing update", e);
            throw new RuntimeException("Update execution failed", e);
        }
    }
    
    /**
     * Verify data consistency between API and database
     */
    public static boolean verifyDataConsistency(String apiData, String dbData, String... fields) {
        try {
            // This is a simplified verification - in real scenarios you might want more sophisticated comparison
            return apiData != null && dbData != null && apiData.equals(dbData);
        } catch (Exception e) {
            logger.error("Error verifying data consistency", e);
            return false;
        }
    }
    
    /**
     * Oracle specific utility methods
     */
    public static List<Map<String, Object>> executeOracleQuery(Connection connection, String sql, Object... params) {
        try {
            // Oracle specific optimizations
            connection.setAutoCommit(false);
            return executeQuery(connection, sql, params);
        } catch (SQLException e) {
            logger.error("Error executing Oracle query", e);
            throw new RuntimeException("Oracle query execution failed", e);
        }
    }
    
    /**
     * MSSQL specific utility methods
     */
    public static List<Map<String, Object>> executeMSSQLQuery(Connection connection, String sql, Object... params) {
        try {
            // MSSQL specific optimizations
            connection.setAutoCommit(true);
            return executeQuery(connection, sql, params);
        } catch (SQLException e) {
            logger.error("Error executing MSSQL query", e);
            throw new RuntimeException("MSSQL query execution failed", e);
        }
    }
    
    /**
     * Test database connectivity
     */
    public static boolean testDatabaseConnection(String url, String username, String password, String driver) {
        try (Connection connection = getDatabaseConnection(url, username, password, driver)) {
            return connection != null && !connection.isClosed();
        } catch (Exception e) {
            logger.error("Database connection test failed", e);
            return false;
        }
    }
    
    /**
     * Get database type from connection
     */
    public static String getDatabaseType(Connection connection) {
        try {
            String databaseProductName = connection.getMetaData().getDatabaseProductName();
            if (databaseProductName.contains("Oracle")) {
                return "ORACLE";
            } else if (databaseProductName.contains("Microsoft SQL Server")) {
                return "MSSQL";
            } else if (databaseProductName.contains("MySQL")) {
                return "MYSQL";
            } else if (databaseProductName.contains("PostgreSQL")) {
                return "POSTGRESQL";
            } else if (databaseProductName.contains("H2")) {
                return "H2";
            } else {
                return "UNKNOWN";
            }
        } catch (SQLException e) {
            logger.error("Error getting database type", e);
            return "UNKNOWN";
        }
    }
}
