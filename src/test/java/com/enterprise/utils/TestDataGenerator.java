package com.enterprise.utils;

import com.github.javafaker.Faker;
import java.util.Random;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/**
 * Test Data Generator Utility
 * Provides methods for generating random test data
 */
public class TestDataGenerator {

    private static final Faker faker = new Faker();
    private static final Random random = new Random();

    // Generate random email
    public static String generateEmail() {
        return faker.internet().emailAddress();
    }

    // Generate random name
    public static String generateFirstName() {
        return faker.name().firstName();
    }

    public static String generateLastName() {
        return faker.name().lastName();
    }

    public static String generateFullName() {
        return faker.name().fullName();
    }

    // Generate random phone number
    public static String generatePhoneNumber() {
        return faker.phoneNumber().phoneNumber();
    }

    // Generate random address
    public static String generateAddress() {
        return faker.address().fullAddress();
    }

    // Generate random company
    public static String generateCompanyName() {
        return faker.company().name();
    }

    // Generate random alphanumeric string
    public static String generateAlphanumeric(int length) {
        String characters = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
        StringBuilder result = new StringBuilder();
        for (int i = 0; i < length; i++) {
            result.append(characters.charAt(random.nextInt(characters.length())));
        }
        return result.toString();
    }

    // Generate random number
    public static int generateRandomNumber(int min, int max) {
        return random.nextInt(max - min + 1) + min;
    }

    // Generate random boolean
    public static boolean generateBoolean() {
        return random.nextBoolean();
    }

    // Generate timestamp
    public static long generateTimestamp() {
        return System.currentTimeMillis();
    }

    // Generate formatted date
    public static String generateDate(String format) {
        LocalDateTime now = LocalDateTime.now();
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern(format);
        return now.format(formatter);
    }

    // Generate UUID
    public static String generateUUID() {
        return java.util.UUID.randomUUID().toString();
    }

    // Generate random price
    public static double generatePrice(double min, double max) {
        return Math.round((min + (max - min) * random.nextDouble()) * 100.0) / 100.0;
    }
}
