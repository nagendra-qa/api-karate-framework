package com.enterprise.runners;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

/**
 * Debug Runner with detailed output
 * This will show you detailed request/response information
 */
public class UserManagementCurlDebugRunner {

    @Test
    void debugWithDetails() {
        Results results = Runner.path("classpath:features/api/users/user-management.feature")
                .outputCucumberJson(true)
                .karateEnv(System.getProperty("karate.env", "qa"))
                .scenarioName("create a new user with debug enabled")
                .parallel(1);

        System.out.println("========================================");
        System.out.println("Test Execution Summary:");
        System.out.println("Total Features: " + results.getFeaturesTotal());
        System.out.println("Features Passed: " + results.getFeaturesPassed());
        System.out.println("Features Failed: " + results.getFeaturesFailed());
        System.out.println("Total Scenarios: " + results.getScenariosTotal());
        System.out.println("Scenarios Failed: " + results.getFailCount());
        System.out.println("Elapsed Time: " + results.getElapsedTime() + " ms");
        System.out.println("Report: " + results.getReportDir() + "/karate-summary.html");
        System.out.println("========================================");

        ParallelRunner.generateReport(results.getReportDir());
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
