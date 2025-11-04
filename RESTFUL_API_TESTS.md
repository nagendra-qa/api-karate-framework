# Restful API Dev Tests - Quick Guide

## What Was Created

I've added comprehensive tests for `https://api.restful-api.dev/objects` with JSON content type:

### 1. GET Objects Test (get-objects.feature)
- Get all objects
- Get specific object by ID
- Validate response structure
- Extract specific fields
- Response time validation
- Negative scenarios (non-existent objects)

### 2. Complete CRUD Operations (crud-operations.feature)
- **GET** - Retrieve all objects
- **POST** - Create new objects
- **PUT** - Update entire object
- **PATCH** - Partial update
- **DELETE** - Delete objects
- Complete CRUD flow test
- Negative test scenarios

### 3. Dedicated Test Runner (RestfulApiDevRunner.java)
- Runs all restful-api.dev tests
- 3 parallel threads
- Automatic reporting

## How to Run

### Run All Restful API Dev Tests
```bash
cd enterprise-karate-framework
mvn test -Dtest=RestfulApiDevRunner
```

### Run Specific Feature File

**GET Tests Only:**
```bash
mvn test -Dkarate.options="classpath:features/api/restful-api-dev/get-objects.feature"
```

**CRUD Tests Only:**
```bash
mvn test -Dkarate.options="classpath:features/api/restful-api-dev/crud-operations.feature"
```

### Run with Specific Tags

**Smoke Tests Only:**
```bash
mvn test -Dkarate.options="classpath:features/api/restful-api-dev --tags @smoke"
```

**GET Tests Only:**
```bash
mvn test -Dkarate.options="classpath:features/api/restful-api-dev --tags @get"
```

**CREATE Tests Only:**
```bash
mvn test -Dkarate.options="classpath:features/api/restful-api-dev --tags @create"
```

**Negative Tests Only:**
```bash
mvn test -Dkarate.options="classpath:features/api/restful-api-dev --tags @negative"
```

### Run Specific Scenario
```bash
# Run only the "Get all objects successfully" scenario
mvn test -Dkarate.options="classpath:features/api/restful-api-dev/get-objects.feature:8"
```

## Test Coverage

### GET Operations (8 Scenarios)
✅ Get all objects successfully
✅ Validate response structure
✅ Get specific object by ID
✅ Extract specific fields
✅ Get non-existent object (negative)
✅ Response time validation
✅ Data type validation
✅ Query parameter filtering

### CREATE Operations (3 Scenarios)
✅ Create new object
✅ Create and verify existence
✅ Create with invalid data (negative)

### UPDATE Operations (2 Scenarios)
✅ Full update (PUT)
✅ Partial update (PATCH)
✅ Update non-existent object (negative)

### DELETE Operations (2 Scenarios)
✅ Delete object successfully
✅ Delete non-existent object (negative)

### Complete Flow (1 Scenario)
✅ End-to-end CRUD flow

## Example Test Execution

```bash
# Navigate to framework directory
cd enterprise-karate-framework

# Run all tests
mvn test -Dtest=RestfulApiDevRunner

# Run only smoke tests
mvn test -Dtest=RestfulApiDevRunner -Dkarate.options="--tags @smoke"

# Run in sequential mode for debugging
mvn test -Dkarate.options="classpath:features/api/restful-api-dev" -Dkarate.options="--threads 1"
```

## View Reports

After running tests:

```bash
# Karate HTML Report
open target/karate-reports/karate-summary.html

# Or navigate to
# target/karate-reports/karate-summary.html
```

## Sample Output

When you run the tests, you'll see output like:

```
[INFO] Running com.enterprise.runners.RestfulApiDevRunner
====================================
Test Execution Completed!
Report Path: target/karate-reports
====================================
[INFO] Tests run: 18, Failures: 0, Errors: 0, Skipped: 0
```

## What Each Test Does

### get-objects.feature

**Scenario 1: Get all objects**
- Calls GET https://api.restful-api.dev/objects
- Validates 200 status
- Checks response is an array
- Validates response time < 5 seconds

**Scenario 2: Get specific object by ID**
- First gets all objects
- Extracts first object ID
- Gets that specific object
- Validates response structure

**Scenario 3: Response validation**
- Gets all objects
- Validates each object has id and name
- Checks data types

### crud-operations.feature

**Complete CRUD Flow:**
1. Creates an object with POST
2. Reads it back with GET
3. Updates it with PUT
4. Deletes it with DELETE
5. Validates each step

## API Endpoints Tested

- `GET /objects` - Get all objects
- `GET /objects/{id}` - Get specific object
- `POST /objects` - Create new object
- `PUT /objects/{id}` - Update entire object
- `PATCH /objects/{id}` - Partial update
- `DELETE /objects/{id}` - Delete object

## Headers Used

All requests include:
```
Accept: application/json
Content-Type: application/json
```

## Next Steps

1. Run the tests to see them in action
2. Check the HTML reports
3. Modify the test data as needed
4. Add more scenarios based on your requirements

## Troubleshooting

If tests fail:

1. Check internet connection (API is external)
2. Verify API is accessible: `curl https://api.restful-api.dev/objects`
3. Check response time - increase timeout if needed
4. Run in sequential mode for debugging: `--threads 1`
