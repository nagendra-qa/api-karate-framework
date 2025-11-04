package com.enterprise.runners;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

/**
 * RESTful API Test Runner
 * Executes tests against the public REST API (restful-api.dev)
 * Usage: mvn test -Dtest=RestfulApiRunner
 */
public class RestfulApiRunner {

    @Test
    void testRestfulApi() {
        Results results = Runner.path("classpath:features/api/restful-api")
                .outputCucumberJson(true)
                .outputJunitXml(true)
                .tags("~@ignore")
                .parallel(3);

        ParallelRunner.generateReport(results.getReportDir());
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }

    @Test
    void testRestfulApiSmoke() {
        Results results = Runner.path("classpath:features/api/restful-api")
                .outputCucumberJson(true)
                .outputJunitXml(true)
                .tags("@smoke")
                .parallel(2);

        ParallelRunner.generateReport(results.getReportDir());
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
