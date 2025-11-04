package com.enterprise.runners;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

/**
 * Regression Test Runner
 * Executes all regression tests
 * Usage: mvn test -Dtest=RegressionTestRunner or mvn test -P regression
 */
public class RegressionTestRunner {

    @Test
    void testRegression() {
        Results results = Runner.path("classpath:features")
                .outputCucumberJson(true)
                .outputJunitXml(true)
                .karateEnv(System.getProperty("karate.env", "qa"))
                .tags("@regression")
                .parallel(5);

        ParallelRunner.generateReport(results.getReportDir());
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
