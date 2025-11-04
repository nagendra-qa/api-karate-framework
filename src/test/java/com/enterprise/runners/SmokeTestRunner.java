package com.enterprise.runners;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

/**
 * Smoke Test Runner
 * Executes only tests tagged with @smoke
 * Usage: mvn test -Dtest=SmokeTestRunner or mvn test -P smoke
 */
public class SmokeTestRunner {

    @Test
    void testSmoke() {
        Results results = Runner.path("classpath:features")
                .outputCucumberJson(true)
                .outputJunitXml(true)
                .karateEnv(System.getProperty("karate.env", "qa"))
                .tags("@smoke")
                .parallel(3);

        ParallelRunner.generateReport(results.getReportDir());
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
