# Enterprise Karate Framework - Complete Structure

## Framework Overview

This is a production-ready, enterprise-level Karate API testing framework with comprehensive features for API test automation.

## Complete File Structure

```
enterprise-karate-framework/
│
├── pom.xml                                    # Maven build configuration with all dependencies
│
├── README.md                                  # Comprehensive documentation
├── QUICKSTART.md                              # Quick start guide
├── .gitignore                                 # Git ignore rules
│
├── Jenkinsfile                                # Jenkins CI/CD pipeline
│
├── .github/
│   └── workflows/
│       └── api-tests.yml                      # GitHub Actions workflow
│
└── src/
    └── test/
        ├── java/
        │   └── com/enterprise/
        │       │
        │       ├── runners/                   # Test Execution Runners
        │       │   ├── ParallelRunner.java    # Parallel execution (5 threads)
        │       │   ├── SmokeTestRunner.java   # Smoke tests only
        │       │   ├── RegressionTestRunner.java  # Regression tests
        │       │   └── SequentialRunner.java  # Sequential execution for debugging
        │       │
        │       └── utils/                     # Utility Classes
        │           ├── TestDataGenerator.java # Generate test data (Faker integration)
        │           ├── DatabaseUtils.java     # Database operations
        │           ├── FileUtils.java         # File operations
        │           ├── DateTimeUtils.java     # Date/time utilities
        │           └── SecurityUtils.java     # Encryption, hashing, encoding
        │
        └── resources/
            │
            ├── features/                      # Feature Files
            │   │
            │   ├── common/                    # Reusable Features
            │   │   ├── authentication.feature # Auth helpers (OAuth, Basic, Bearer)
            │   │   ├── helpers.feature        # Common helpers & utilities
            │   │   └── database.feature       # Database operations
            │   │
            │   └── api/                       # API Tests
            │       ├── users/
            │       │   └── user-management.feature    # User CRUD + validations
            │       ├── products/
            │       │   └── product-management.feature # Product CRUD + validations
            │       └── orders/
            │           └── order-management.feature   # Order management
            │
            ├── data/                          # Test Data
            │   │
            │   ├── payloads/                  # Request Payloads (JSON)
            │   │   ├── user-create.json
            │   │   ├── product-create.json
            │   │   └── order-create.json
            │   │
            │   ├── schemas/                   # JSON Schemas for validation
            │   │   ├── user-schema.json
            │   │   └── product-schema.json
            │   │
            │   └── headers/                   # Common Headers
            │       └── common-headers.json
            │
            ├── karate-config.js               # Global Configuration (Environments, Functions)
            ├── logback-test.xml               # Logging Configuration
            └── application.properties         # Application Properties
```

## Key Features Implemented

### 1. Test Runners (4 Types)
- **ParallelRunner**: Execute tests with 5 parallel threads
- **SmokeTestRunner**: Run smoke tests only (@smoke tag)
- **RegressionTestRunner**: Run regression tests (@regression tag)
- **SequentialRunner**: Run tests sequentially for debugging

### 2. Environment Support (4 Environments)
- Development (dev)
- QA (qa) - Default
- Staging (staging)
- Production (prod)

### 3. Test Features Covered

#### User Management API
- Create user (positive & negative scenarios)
- Get user by ID
- Get all users with pagination
- Update user (PUT & PATCH)
- Delete user
- Search users
- Validation: duplicate email, invalid format, missing fields

#### Product Management API
- Create product
- Get product by ID
- Get all products with filters (category, price range, pagination)
- Update product (price, inventory)
- Delete product
- Negative: duplicate SKU, invalid price

#### Order Management API
- Create order
- Update order status
- Get order details
- Cancel order
- Search orders by customer
- Negative: invalid items

### 4. Utility Classes (5 Utilities)

**TestDataGenerator.java**
- Generate random emails, names, phone numbers
- Generate UUIDs, alphanumeric strings
- Generate random numbers, prices, dates
- Uses JavaFaker library

**DatabaseUtils.java**
- Execute SELECT queries
- Execute INSERT/UPDATE/DELETE queries
- Connection management
- Result set handling

**DateTimeUtils.java**
- Get current date/time in custom formats
- Get future/past dates
- Timestamp generation
- Common date format constants

**SecurityUtils.java**
- MD5 & SHA-256 hashing
- HMAC signature generation
- Base64 encoding/decoding
- Encryption utilities

**FileUtils.java**
- Read/Write files
- File existence check
- File deletion

### 5. Reusable Components

**authentication.feature**
- OAuth token generation
- Basic auth header generation
- Bearer token header generation

**helpers.feature**
- Common headers setup
- Wait/sleep functions
- Retry logic
- Response time validation
- Random test data generation

**database.feature**
- SELECT query execution
- INSERT query execution
- Test data cleanup

### 6. Test Data Management
- External JSON payloads
- JSON schema validation
- Common headers configuration
- Environment-specific data

### 7. Configuration Features

**karate-config.js**
- Environment-specific configuration
- SSL/TLS configuration
- Timeout configuration
- Retry logic
- Custom utility functions
- Log configuration

**logback-test.xml**
- Console logging
- File logging with rotation
- Error-specific log file
- Configurable log levels

### 8. CI/CD Integration

**Jenkinsfile**
- Parameterized builds (environment, test suite, threads)
- HTML report publishing
- JUnit report integration
- Artifact archiving
- Email/Slack notifications

**GitHub Actions (api-tests.yml)**
- Trigger on push/PR/schedule
- Manual workflow dispatch
- Matrix strategy for multiple Java versions
- Test result publishing
- Artifact upload
- Slack notifications on failure

### 9. Reporting
- Karate built-in HTML reports
- Allure report integration
- JUnit XML reports
- Timeline reports
- Tag-based reports

### 10. Dependencies Included

**Core:**
- Karate 1.4.1 (Core & JUnit5)
- JUnit 5.10.0
- TestNG 7.8.0

**Utilities:**
- JavaFaker (test data generation)
- Apache POI (Excel support)
- Jackson & Gson (JSON processing)
- Commons IO & Lang3

**Reporting:**
- Allure 2.25.0

**Database:**
- H2 Database
- MySQL Connector

**Logging:**
- Logback 1.4.14
- SLF4J 2.0.9

**Others:**
- Lombok 1.18.30
- REST Assured 5.4.0
- AssertJ 3.24.2

## Maven Profiles

### Environment Profiles
```bash
mvn test -P dev      # Development
mvn test -P qa       # QA (default)
mvn test -P staging  # Staging
mvn test -P prod     # Production
```

### Execution Profiles
```bash
mvn test -P smoke      # Smoke tests only
mvn test -P regression # Regression tests only
mvn test -P sanity     # Sanity tests only
mvn test -P parallel   # Parallel execution
```

## Common Commands

```bash
# Build project
mvn clean install -DskipTests

# Run all tests
mvn clean test

# Run smoke tests on QA
mvn test -Dtest=SmokeTestRunner -Dkarate.env=qa

# Run regression tests in parallel
mvn test -P regression -P parallel

# Run specific feature
mvn test -Dkarate.options="classpath:features/api/users/user-management.feature"

# Run with tags
mvn test -Dkarate.options="--tags @smoke"
mvn test -Dkarate.options="--tags @regression"
mvn test -Dkarate.options="--tags ~@ignore"

# Generate Allure report
mvn allure:serve

# View Karate report
open target/karate-reports/karate-summary.html
```

## Tags Used

- `@smoke` - Critical test cases for smoke testing
- `@regression` - Comprehensive test cases for regression
- `@sanity` - Basic sanity checks
- `@create` - Create/POST operations
- `@read` - Read/GET operations
- `@update` - Update/PUT/PATCH operations
- `@delete` - Delete operations
- `@negative` - Negative test scenarios
- `@ignore` - Skip these tests

## Best Practices Implemented

1. **Separation of Concerns**: Tests, data, and utilities are separated
2. **Reusability**: Common scenarios in separate feature files
3. **Data-Driven**: External JSON files for test data
4. **Environment Management**: Multi-environment support
5. **Parallel Execution**: Faster feedback with parallel tests
6. **Comprehensive Logging**: Structured logging for debugging
7. **Schema Validation**: JSON schema validation for responses
8. **CI/CD Ready**: Jenkins and GitHub Actions integration
9. **Security**: SSL support, encryption utilities, no hardcoded credentials
10. **Documentation**: Comprehensive README and quick start guide

## Next Steps

1. Update `karate-config.js` with your actual API endpoints
2. Update test data in `data/payloads/` to match your API
3. Add SSL certificates to `src/test/resources/certs/` if needed
4. Configure CI/CD pipeline with your credentials
5. Run smoke tests to validate setup
6. Add more feature files for your specific APIs

## Support & Resources

- **Karate Documentation**: https://github.com/karatelabs/karate
- **Maven Documentation**: https://maven.apache.org/guides/
- **Allure Documentation**: https://docs.qameta.io/allure/

---

**Framework Version**: 1.0.0
**Created**: 2025
**License**: MIT
