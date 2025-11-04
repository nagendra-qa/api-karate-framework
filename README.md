# Enterprise Karate API Testing Framework

A comprehensive, enterprise-level API testing framework built with Karate DSL, designed for scalability, maintainability, and robust test automation.

## Table of Contents
- [Features](#features)
- [Prerequisites](#prerequisites)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Running Tests](#running-tests)
- [Configuration](#configuration)
- [Test Data Management](#test-data-management)
- [Reporting](#reporting)
- [CI/CD Integration](#cicd-integration)
- [Best Practices](#best-practices)
- [Contributing](#contributing)

## Features

### Core Capabilities
- **Multi-Environment Support**: Dev, QA, Staging, and Production configurations
- **Parallel Execution**: Run tests concurrently for faster feedback
- **Modular Test Runners**: Smoke, Regression, Sanity, and Sequential runners
- **Reusable Components**: Common authentication, helpers, and database utilities
- **Data-Driven Testing**: External test data management with JSON payloads
- **Schema Validation**: JSON schema validation for API responses
- **Advanced Reporting**: Built-in Karate reports + Allure integration
- **CI/CD Ready**: Jenkins and GitHub Actions pipelines included
- **Comprehensive Logging**: Structured logging with Logback
- **Security Features**: SSL/TLS support, encryption utilities
- **Database Support**: Built-in database utilities for validation

### Test Coverage
- ✅ CRUD Operations (Create, Read, Update, Delete)
- ✅ Positive & Negative Testing
- ✅ Data Validation & Schema Validation
- ✅ Authentication & Authorization
- ✅ Performance & Response Time Validation
- ✅ Error Handling & Edge Cases
- ✅ Search & Filter Operations
- ✅ Pagination Testing

## Prerequisites

- **Java**: JDK 17 or higher
- **Maven**: 3.8.x or higher
- **IDE**: IntelliJ IDEA / Eclipse / VS Code (with Karate plugin)

## Project Structure

```
enterprise-karate-framework/
│
├── src/
│   ├── test/
│   │   ├── java/
│   │   │   └── com/enterprise/
│   │   │       ├── runners/                  # Test runners
│   │   │       │   ├── ParallelRunner.java
│   │   │       │   ├── SmokeTestRunner.java
│   │   │       │   ├── RegressionTestRunner.java
│   │   │       │   └── SequentialRunner.java
│   │   │       │
│   │   │       └── utils/                    # Utility classes
│   │   │           ├── TestDataGenerator.java
│   │   │           ├── DatabaseUtils.java
│   │   │           ├── FileUtils.java
│   │   │           ├── DateTimeUtils.java
│   │   │           └── SecurityUtils.java
│   │   │
│   │   └── resources/
│   │       ├── features/                     # Feature files
│   │       │   ├── api/
│   │       │   │   ├── users/
│   │       │   │   │   └── user-management.feature
│   │       │   │   ├── products/
│   │       │   │   │   └── product-management.feature
│   │       │   │   └── orders/
│   │       │   │       └── order-management.feature
│   │       │   │
│   │       │   └── common/                   # Reusable features
│   │       │       ├── authentication.feature
│   │       │       ├── helpers.feature
│   │       │       └── database.feature
│   │       │
│   │       ├── data/
│   │       │   ├── payloads/                 # Request payloads
│   │       │   │   ├── user-create.json
│   │       │   │   ├── product-create.json
│   │       │   │   └── order-create.json
│   │       │   │
│   │       │   ├── schemas/                  # JSON schemas
│   │       │   │   ├── user-schema.json
│   │       │   │   └── product-schema.json
│   │       │   │
│   │       │   └── headers/                  # Common headers
│   │       │       └── common-headers.json
│   │       │
│   │       ├── karate-config.js             # Global configuration
│   │       └── logback-test.xml             # Logging configuration
│
├── .github/
│   └── workflows/
│       └── api-tests.yml                     # GitHub Actions pipeline
│
├── Jenkinsfile                               # Jenkins pipeline
├── pom.xml                                   # Maven configuration
└── README.md                                 # This file
```

## Getting Started

### 1. Clone the Repository
```bash
git clone <repository-url>
cd enterprise-karate-framework
```

### 2. Install Dependencies
```bash
mvn clean install -DskipTests
```

### 3. Configure Environment
Update `src/test/resources/karate-config.js` with your API endpoints:
```javascript
if (env === 'qa') {
    config.baseUrl = 'https://your-qa-api.com/api/v1';
    config.authUrl = 'https://your-qa-auth.com/oauth/token';
}
```

### 4. Run Your First Test
```bash
mvn test -Dtest=SmokeTestRunner
```

## Running Tests

### Run All Tests
```bash
mvn clean test
```

### Run Specific Test Suite

#### Smoke Tests
```bash
mvn test -Dtest=SmokeTestRunner
# OR
mvn test -P smoke
```

#### Regression Tests
```bash
mvn test -Dtest=RegressionTestRunner
# OR
mvn test -P regression
```

#### Parallel Execution
```bash
mvn test -Dtest=ParallelRunner
# OR
mvn test -P parallel
```

#### Sequential Execution (for debugging)
```bash
mvn test -Dtest=SequentialRunner
```

### Run Tests for Specific Environment
```bash
mvn test -Dkarate.env=qa
mvn test -Dkarate.env=staging
mvn test -Dkarate.env=prod
```

### Run Specific Feature File
```bash
mvn test -Dkarate.options="classpath:features/api/users/user-management.feature"
```

### Run Tests with Specific Tag
```bash
mvn test -Dkarate.options="--tags @smoke"
mvn test -Dkarate.options="--tags @regression"
mvn test -Dkarate.options="--tags ~@ignore"  # Exclude ignored tests
```

### Run with Custom Thread Count
```bash
mvn test -Dkarate.options="--threads 10"
```

## Configuration

### Environment Configuration
Edit `src/test/resources/karate-config.js`:

```javascript
// Add your environment-specific configurations
if (env === 'qa') {
    config.baseUrl = 'https://qa-api.example.com/api/v1';
    config.username = 'qa_user';
    config.password = 'qa_password';
}
```

### SSL/TLS Configuration
```javascript
karate.configure('ssl', {
    keyStore: 'classpath:certs/your-cert.jks',
    keyStorePassword: 'your-password',
    trustAll: true
});
```

### Timeout Configuration
```javascript
karate.configure('connectTimeout', 30000);
karate.configure('readTimeout', 60000);
```

## Test Data Management

### Using Test Data Generator
```gherkin
* def TestDataGen = Java.type('com.enterprise.utils.TestDataGenerator')
* def randomEmail = TestDataGen.generateEmail()
* def randomName = TestDataGen.generateFullName()
```

### External JSON Payloads
```gherkin
* def userPayload = read('classpath:data/payloads/user-create.json')
* set userPayload.email = randomEmail
* request userPayload
```

### Schema Validation
```gherkin
* def schema = read('classpath:data/schemas/user-schema.json')
* match response == schema
```

## Reporting

### Karate Built-in Reports
After test execution, reports are generated at:
- `target/karate-reports/karate-summary.html` - Summary report
- `target/karate-reports/karate-timeline.html` - Timeline view
- `target/karate-reports/karate-tags.html` - Tag-based view

### Allure Reports
```bash
# Generate Allure report
mvn allure:serve

# Generate and open report
mvn allure:report
```

### View Reports in Browser
```bash
open target/karate-reports/karate-summary.html
```

## CI/CD Integration

### Jenkins
1. Copy `Jenkinsfile` to your repository root
2. Create a new Pipeline job in Jenkins
3. Configure SCM and point to your repository
4. Run the pipeline with parameters:
   - Environment: dev/qa/staging/prod
   - Test Suite: smoke/regression/sanity/all

### GitHub Actions
1. Workflow is defined in `.github/workflows/api-tests.yml`
2. Automatically runs on push/PR to main/develop
3. Manual trigger available via workflow_dispatch
4. Daily scheduled runs at 2 AM UTC

### Running in Docker
```dockerfile
FROM maven:3.8-openjdk-17
WORKDIR /app
COPY . .
RUN mvn clean test -Dkarate.env=qa
```

## Best Practices

### 1. Feature File Organization
- Group related scenarios in the same feature file
- Use meaningful feature and scenario names
- Add tags for easy filtering (@smoke, @regression, @negative)

### 2. Reusability
- Create reusable scenarios in `features/common/`
- Use `call read()` to invoke reusable features
- Extract common data to JSON files

### 3. Data Management
- Keep test data separate from test logic
- Use data generators for dynamic data
- Never hardcode sensitive data (use environment variables)

### 4. Assertions
- Always validate response status
- Verify response structure and data types
- Check response time for performance testing
```gherkin
Then status 200
And match response.id == '#present'
And match responseTime < 3000
```

### 5. Error Handling
- Always include negative test scenarios
- Test edge cases and boundary conditions
- Validate error messages and status codes

### 6. Naming Conventions
- Feature files: `kebab-case.feature`
- Scenarios: Descriptive sentences
- Variables: `camelCase`

## Utility Classes

### TestDataGenerator
```java
String email = TestDataGenerator.generateEmail();
String name = TestDataGenerator.generateFullName();
int randomNum = TestDataGenerator.generateRandomNumber(1, 100);
String uuid = TestDataGenerator.generateUUID();
```

### DatabaseUtils
```java
List<Map<String, Object>> results = DatabaseUtils.executeQuery(
    jdbcUrl, username, password, "SELECT * FROM users"
);
```

### DateTimeUtils
```java
String date = DateTimeUtils.getCurrentDateTime("yyyy-MM-dd");
String futureDate = DateTimeUtils.getFutureDate(7, "yyyy-MM-dd");
```

### SecurityUtils
```java
String hash = SecurityUtils.generateSHA256("password");
String encoded = SecurityUtils.base64Encode("data");
String hmac = SecurityUtils.generateHMAC("data", "secret");
```

## Troubleshooting

### Common Issues

**Issue**: Tests fail with connection timeout
```bash
# Solution: Increase timeout in karate-config.js
karate.configure('connectTimeout', 60000);
```

**Issue**: SSL certificate errors
```bash
# Solution: Trust all certificates (dev/qa only)
karate.configure('ssl', true);
```

**Issue**: Parallel execution issues
```bash
# Solution: Reduce thread count
mvn test -Dkarate.options="--threads 3"
```

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License.

## Support

For questions or support:
- Create an issue in the repository
- Contact the QA team
- Refer to [Karate Documentation](https://github.com/karatelabs/karate)

---

**Happy Testing!** 🚀
