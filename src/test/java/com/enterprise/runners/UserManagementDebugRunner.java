package com.enterprise.runners;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

/**
 * User Management Debug Runner
 * Runs tests with detailed debugging output
 * Usage: Run this class to debug user management tests
 */
public class UserManagementDebugRunner {

    @Test
    void debugUserManagement() {
        Results results = Runner.path("classpath:features/api/users/user-management.feature")
                .outputCucumberJson(true)
                .outputJunitXml(true)
                .karateEnv(System.getProperty("karate.env", "qa"))
                .scenarioName("create a new user with debug enabled")  // Run debug scenario
                .parallel(1);  // Run sequentially for easier debugging

        // Print detailed results
        System.out.println("========================================");
        System.out.println("Debug Results:");
        System.out.println("Features Total: " + results.getFeaturesTotal());
        System.out.println("Features Passed: " + results.getFeaturesPassed());
        System.out.println("Features Failed: " + results.getFeaturesFailed());
        System.out.println("Scenarios Total: " + results.getScenariosTotal());
        System.out.println("Scenarios Failed: " + results.getFailCount());
        System.out.println("Time Elapsed: " + results.getElapsedTime() + " ms");
        System.out.println("Report Directory: " + results.getReportDir());
        System.out.println("========================================");

        if (results.getFailCount() > 0) {
            System.out.println("\nERROR MESSAGES:");
            System.out.println(results.getErrorMessages());
        }

        ParallelRunner.generateReport(results.getReportDir());

        // Don't fail the test - just show results for debugging
        // assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
