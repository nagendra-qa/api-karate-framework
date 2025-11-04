package com.enterprise.runners;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

/**
 * Sequential Test Runner
 * Executes tests one by one (useful for debugging)
 * Usage: mvn test -Dtest=SequentialRunner
 */
public class SequentialRunner {

    @Test
    void testSequential() {
        Results results = Runner.path("classpath:features")
                .outputCucumberJson(true)
                .outputJunitXml(true)
                .karateEnv(System.getProperty("karate.env", "qa"))
                .tags("~@ignore")
                .parallel(1); // Sequential execution

        ParallelRunner.generateReport(results.getReportDir());
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
