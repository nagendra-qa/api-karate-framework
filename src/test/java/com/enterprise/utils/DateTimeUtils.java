package com.enterprise.utils;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/**
 * Date and Time Utility Helper
 * Provides methods for date/time operations
 */
public class DateTimeUtils {

    /**
     * Get current date time in specified format
     */
    public static String getCurrentDateTime(String pattern) {
        LocalDateTime now = LocalDateTime.now();
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern(pattern);
        return now.format(formatter);
    }

    /**
     * Get current timestamp in milliseconds
     */
    public static long getCurrentTimestamp() {
        return System.currentTimeMillis();
    }

    /**
     * Get future date by adding days
     */
    public static String getFutureDate(int daysToAdd, String pattern) {
        LocalDateTime future = LocalDateTime.now().plusDays(daysToAdd);
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern(pattern);
        return future.format(formatter);
    }

    /**
     * Get past date by subtracting days
     */
    public static String getPastDate(int daysToSubtract, String pattern) {
        LocalDateTime past = LocalDateTime.now().minusDays(daysToSubtract);
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern(pattern);
        return past.format(formatter);
    }

    /**
     * Common date format patterns
     */
    public static final String YYYY_MM_DD = "yyyy-MM-dd";
    public static final String YYYY_MM_DD_HH_MM_SS = "yyyy-MM-dd HH:mm:ss";
    public static final String DD_MM_YYYY = "dd-MM-yyyy";
    public static final String ISO_8601 = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'";
}
