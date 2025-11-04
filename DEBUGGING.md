# Karate Debugging Guide

## Quick Reference: Available Methods on Results Object (Karate 1.4.1)

```java
// Correct methods available on com.intuit.karate.Results for Karate 1.4.1
results.getReportDir()          // String - Report directory path
results.getFailCount()          // int - Number of failed scenarios
results.getFeaturesTotal()      // int - Total features executed
results.getFeaturesPassed()     // int - Number of features passed
results.getFeaturesFailed()     // int - Number of features failed
results.getScenariosTotal()     // int - Total scenarios executed
results.getElapsedTime()        // double - Execution time in ms
results.getErrorMessages()      // String - Error messages if any
```

## How to Run Debug Tests

### Option 1: Run Debug Scenario via IntelliJ
1. Open `UserManagementDebugRunner.java`
2. Right-click on `debugUserManagement()` method
3. Click **"Run 'debugUserManagement()'"**

### Option 2: Run via Maven
```bash
# Run the debug runner
mvn test -Dtest=UserManagementDebugRunner

# Or run just the @debug tagged scenario
mvn test -Dtest=UserManagementRunner -Dkarate.options="--tags @debug"
```

### Option 3: Run from Terminal with Detailed Output
```bash
mvn test -Dtest=UserManagementCurlDebugRunner
```

## Debug Output Example

When you run `UserManagementDebugRunner`, you'll see:

```
========================================
Debug Results:
Total Scenarios: 1
Passed: 1
Failed: 0
Time Elapsed: 1234.5 ms
Report Directory: target/karate-reports
========================================

========== DEBUG: Original Payload ==========
{
  "name" : "John Doe",
  "email" : "john.doe@example.com",
  "phone" : "1234567890",
  ...
}

========== DEBUG: Modified Payload ==========
{
  "name" : "Random Name",
  "email" : "random123@test.com",
  ...
}

========== DEBUG: Sending Request ==========
URL: https://api.example.com/users

========== DEBUG: Response Received ==========
Status Code: 201
Response Time: 234 ms
Response Body: {...}

========== DEBUG: Test Complete ==========
Created User ID: usr_abc123
```

## View HTML Reports

After running any test:

```bash
# Mac
open target/karate-reports/karate-summary.html

# Windows
start target/karate-reports/karate-summary.html

# Linux
xdg-open target/karate-reports/karate-summary.html
```

The HTML report shows:
- Complete request/response for each step
- Headers, body, status codes
- Timing information
- Which assertions passed/failed
- Screenshots (for UI tests)

## Common Debug Techniques

### 1. Print Variables
```gherkin
* def myVar = 'test'
* print 'Variable value:', myVar
* print 'Type:', karate.typeOf(myVar)
```

### 2. Pretty Print JSON
```gherkin
* def jsonData = { name: 'John', age: 30 }
* print karate.pretty(jsonData)
```

### 3. Enable Detailed Logging
```gherkin
* configure logPrettyRequest = true
* configure logPrettyResponse = true
```

### 4. Check Response Details
```gherkin
* print 'Status:', responseStatus
* print 'Time:', responseTime
* print 'Headers:', responseHeaders
* print 'Cookies:', responseCookies
* print 'Body:', karate.pretty(response)
```

### 5. Pause Execution (Interactive Debug)
```gherkin
* karate.pause()  # Test will pause here, press Enter to continue
```

## Debugging Failed Tests

When a test fails, check:

1. **Console Output** - Look for print statements and error messages
2. **HTML Report** - See exact request/response at failure point
3. **Error Message** - Read the assertion that failed
4. **Response Status** - Check if API returned expected status code
5. **Response Body** - Verify API response structure matches expectations

## Example: Debug a Failing Test

```gherkin
Scenario: Debug failing authentication
  * def credentials = { username: 'admin', password: 'wrong' }

  # Debug: Print what we're sending
  * print '===== REQUEST DEBUG ====='
  * print 'Credentials:', credentials

  * request credentials
  When method post

  # Debug: Print what we got back
  * print '===== RESPONSE DEBUG ====='
  * print 'Status:', responseStatus
  * print 'Response:', karate.pretty(response)

  Then status 200  # This will fail, but we'll see why
```

## Tips

- Use `@debug` tag to mark debug scenarios
- Run debug scenarios in isolation
- Check HTML reports for visual analysis
- Use print statements liberally during development
- Remove or comment out debug code before committing
