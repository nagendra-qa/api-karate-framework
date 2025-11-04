package com.enterprise.runners;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

/**
 * Restful API Dev Test Runner
 * Executes tests for restful-api.dev endpoints
 * Usage: mvn test -Dtest=RestfulApiDevRunner
 */
public class RestfulApiDevRunner {

    @Test
    void testRestfulApiDev() {
        Results results = Runner.path("classpath:features/api/restful-api-dev")
                .outputCucumberJson(true)
                .outputJunitXml(true)
                .tags("~@ignore")
                .parallel(3);

        ParallelRunner.generateReport(results.getReportDir());
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
