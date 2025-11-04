package com.enterprise.runners;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

/**
 * Product Management Test Runner
 * Executes product management feature tests
 * Usage: Run this class directly in IntelliJ or use: mvn test -Dtest=ProductManagementRunner
 */
public class ProductManagementRunner {

    @Test
    void testProductManagement() {
        Results results = Runner.path("classpath:features/api/products/product-management.feature")
                .outputCucumberJson(true)
                .outputJunitXml(true)
                .karateEnv(System.getProperty("karate.env", "qa"))
                .parallel(1);

        ParallelRunner.generateReport(results.getReportDir());
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
