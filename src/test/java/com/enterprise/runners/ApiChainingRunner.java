package com.enterprise.runners;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

/**
 * API Chaining Test Runner
 * Executes chained API test scenarios where one API's response is used in another
 * Usage: mvn test -Dtest=ApiChainingRunner
 */
public class ApiChainingRunner {

    @Test
    void testApiChaining() {
        Results results = Runner.path("classpath:features/api/restful-api/api-chaining.feature")
                .outputCucumberJson(true)
                .outputJunitXml(true)
                .tags("~@ignore")
                .parallel(1); // Sequential execution to maintain data consistency

        ParallelRunner.generateReport(results.getReportDir());
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }

    @Test
    void testApiChainingSmoke() {
        Results results = Runner.path("classpath:features/api/restful-api/api-chaining.feature")
                .outputCucumberJson(true)
                .outputJunitXml(true)
                .tags("@smoke and @chain")
                .parallel(1);

        ParallelRunner.generateReport(results.getReportDir());
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
