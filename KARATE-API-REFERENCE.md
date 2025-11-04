# Karate 1.4.1 - Quick Reference Card

## Results API Methods (Karate 1.4.1)

### ✅ Available Methods:
```java
Results results = Runner.path(...).parallel(1);

// Counts
results.getFailCount()          // Failed scenarios count
results.getFeaturesTotal()      // Total features
results.getFeaturesPassed()     // Passed features
results.getFeaturesFailed()     // Failed features
results.getScenariosTotal()     // Total scenarios

// Other
results.getElapsedTime()        // Execution time (ms)
results.getReportDir()          // Report directory path
results.getErrorMessages()      // Error messages string
```

### ❌ NOT Available in 1.4.1:
```java
results.getPassedCount()        // Does NOT exist
results.getSkippedCount()       // Does NOT exist
results.getScenariosPassedCount() // Does NOT exist
results.reportDir()             // Does NOT exist (method, not on Runner)
```

## Calculating Passed Scenarios
```java
int totalScenarios = results.getScenariosTotal();
int failedScenarios = results.getFailCount();
int passedScenarios = totalScenarios - failedScenarios;

System.out.println("Passed: " + passedScenarios + " / " + totalScenarios);
```

## Example Debug Runner
```java
@Test
void debugTest() {
    Results results = Runner.path("classpath:features/api/users")
            .karateEnv("qa")
            .parallel(1);

    System.out.println("Features: " + results.getFeaturesPassed() + "/" + results.getFeaturesTotal());
    System.out.println("Scenarios Failed: " + results.getFailCount());
    System.out.println("Time: " + results.getElapsedTime() + " ms");
    System.out.println("Report: " + results.getReportDir());

    assertEquals(0, results.getFailCount(), results.getErrorMessages());
}
```

## Common Patterns

### Pattern 1: Simple Runner
```java
Results results = Runner.path("classpath:features")
        .parallel(5);
assertEquals(0, results.getFailCount());
```

### Pattern 2: Debug Runner (Don't Fail)
```java
Results results = Runner.path("classpath:features")
        .scenarioName("My Scenario")
        .parallel(1);

if (results.getFailCount() > 0) {
    System.out.println(results.getErrorMessages());
}
// Don't assert - just show results
```

### Pattern 3: Conditional Test
```java
Results results = Runner.path("classpath:features")
        .tags("@smoke")
        .parallel(3);

int failed = results.getFailCount();
int total = results.getScenariosTotal();
int passed = total - failed;

System.out.println("Pass Rate: " + (passed * 100.0 / total) + "%");
assertEquals(0, failed, "Some scenarios failed!");
```
