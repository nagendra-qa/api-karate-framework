package com.enterprise.runners;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

/**
 * Order Management Test Runner
 * Executes order management feature tests
 * Usage: Run this class directly in IntelliJ or use: mvn test -Dtest=OrderManagementRunner
 */
public class OrderManagementRunner {

    @Test
    void testOrderManagement() {
        Results results = Runner.path("classpath:features/api/orders/order-management.feature")
                .outputCucumberJson(true)
                .outputJunitXml(true)
                .karateEnv(System.getProperty("karate.env", "qa"))
                .parallel(1);

        ParallelRunner.generateReport(results.getReportDir());
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }

    @Test
    void testSingleScenario() {
        // Run specific scenario by name
        Results results = Runner.path("classpath:features/api/orders/order-management.feature")
                .outputCucumberJson(true)
                .outputJunitXml(true)
                .karateEnv(System.getProperty("karate.env", "qa"))
                .scenarioName("Update order status")
                .parallel(1);

        ParallelRunner.generateReport(results.getReportDir());
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
