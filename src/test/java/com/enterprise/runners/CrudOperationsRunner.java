package com.enterprise.runners;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

/**
 * CRUD Operations Test Runner
 * Executes CRUD operations feature tests
 * Usage: Run this class directly in IntelliJ or use: mvn test -Dtest=CrudOperationsRunner
 */
public class CrudOperationsRunner {

    @Test
    void testCrudOperations() {
        Results results = Runner.path("classpath:features/api/restful-api-dev/crud-operations.feature")
                .outputCucumberJson(true)
                .outputJunitXml(true)
                .karateEnv(System.getProperty("karate.env", "qa"))
                .parallel(1);

        ParallelRunner.generateReport(results.getReportDir());
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
