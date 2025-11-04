# Quick Start Guide

## Setup (5 minutes)

### 1. Prerequisites Check
```bash
java -version  # Should be 17+
mvn -version   # Should be 3.8+
```

### 2. Build Project
```bash
mvn clean install -DskipTests
```

### 3. Run Smoke Tests
```bash
mvn test -Dtest=SmokeTestRunner -Dkarate.env=qa
```

## Common Commands

```bash
# Run all tests
mvn clean test

# Run smoke tests
mvn test -P smoke

# Run regression tests
mvn test -P regression

# Run with parallel execution
mvn test -Dtest=ParallelRunner

# Run specific feature
mvn test -Dkarate.options="classpath:features/api/users/user-management.feature"

# Run tests with specific tag
mvn test -Dkarate.options="--tags @smoke"

# Change environment
mvn test -Dkarate.env=staging

# Generate Allure report
mvn allure:serve
```

## View Reports

```bash
# Karate HTML report
open target/karate-reports/karate-summary.html

# Allure report
mvn allure:serve
```

## Project Structure Quick Reference

```
src/test/
├── java/com/enterprise/
│   ├── runners/          # Test execution entry points
│   └── utils/            # Helper utilities
└── resources/
    ├── features/         # Test scenarios (.feature files)
    │   ├── api/          # API tests by module
    │   └── common/       # Reusable scenarios
    ├── data/             # Test data
    │   ├── payloads/     # Request bodies
    │   ├── schemas/      # JSON schemas
    │   └── headers/      # Common headers
    └── karate-config.js  # Environment configuration
```

## Writing Your First Test

Create `src/test/resources/features/api/hello.feature`:

```gherkin
Feature: Hello World API

  Background:
    * url baseUrl

  @smoke
  Scenario: Get hello message
    Given path '/hello'
    When method get
    Then status 200
    And match response.message == 'Hello World'
```

Run it:
```bash
mvn test -Dkarate.options="classpath:features/api/hello.feature"
```

## Configuration

Edit `src/test/resources/karate-config.js`:

```javascript
if (env === 'qa') {
    config.baseUrl = 'https://your-api.com/api/v1';
    config.username = 'your_username';
    config.password = 'your_password';
}
```

## Need Help?

- See full [README.md](README.md) for detailed documentation
- Check [Karate Documentation](https://github.com/karatelabs/karate)
- Review example tests in `features/api/` directory
