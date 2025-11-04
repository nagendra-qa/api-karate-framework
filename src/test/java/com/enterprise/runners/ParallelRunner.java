package com.enterprise.runners;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

/**
 * Parallel Test Runner
 * Executes all tests in parallel for faster execution
 * Usage: mvn test -Dtest=ParallelRunner
 */
public class ParallelRunner {

    @Test
    void testParallel() {
        Results results = Runner.path("classpath:features")
                .outputCucumberJson(true)
                .outputJunitXml(true)
                .karateEnv(System.getProperty("karate.env", "qa"))
                .tags("~@ignore")
                .parallel(5); // 5 parallel threads

        generateReport(results.getReportDir());
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }

    public static void generateReport(String karateOutputPath) {
        // Generate Cucumber HTML reports
        System.out.println("====================================");
        System.out.println("Test Execution Completed!");
        System.out.println("Report Path: " + karateOutputPath);
        System.out.println("====================================");
    }
}
