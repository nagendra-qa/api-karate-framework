package com.enterprise.utils;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Database Utility Helper
 * Provides methods for database operations
 */
public class DatabaseUtils {

    private static final Logger logger = LoggerFactory.getLogger(DatabaseUtils.class);

    /**
     * Execute SELECT query and return results as List of Maps
     */
    public static List<Map<String, Object>> executeQuery(String jdbcUrl, String username,
                                                           String password, String query) {
        List<Map<String, Object>> results = new ArrayList<>();

        try (Connection conn = DriverManager.getConnection(jdbcUrl, username, password);
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(query)) {

            ResultSetMetaData metaData = rs.getMetaData();
            int columnCount = metaData.getColumnCount();

            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                for (int i = 1; i <= columnCount; i++) {
                    row.put(metaData.getColumnName(i), rs.getObject(i));
                }
                results.add(row);
            }

            logger.info("Query executed successfully. Rows returned: " + results.size());

        } catch (SQLException e) {
            logger.error("Database query failed: " + query, e);
            throw new RuntimeException("Database query failed", e);
        }

        return results;
    }

    /**
     * Execute UPDATE/INSERT/DELETE query
     */
    public static int executeUpdate(String jdbcUrl, String username,
                                     String password, String query) {
        int rowsAffected = 0;

        try (Connection conn = DriverManager.getConnection(jdbcUrl, username, password);
             Statement stmt = conn.createStatement()) {

            rowsAffected = stmt.executeUpdate(query);
            logger.info("Update executed successfully. Rows affected: " + rowsAffected);

        } catch (SQLException e) {
            logger.error("Database update failed: " + query, e);
            throw new RuntimeException("Database update failed", e);
        }

        return rowsAffected;
    }
}
