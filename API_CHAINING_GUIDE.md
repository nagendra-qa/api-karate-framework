# API Chaining - Complete Guide

## Overview
API chaining is when one API's response (like an ID) is used in subsequent API calls. This document explains all the chaining scenarios implemented.

## Chaining Scenarios

### Chain 1: Basic CRUD Flow
**Flow:** Create → Read → Update → Delete
- **Step 1**: POST to create object, capture ID
- **Step 2**: GET object using ID from Step 1
- **Step 3**: PUT to update using same ID
- **Step 4**: DELETE using same ID

**Use Case**: Complete lifecycle testing

### Chain 2: Multiple Objects Management
**Flow:** Create 3 Objects → Get All by IDs → Delete All
- **Step 1-3**: Create iPhone, iPad, MacBook (capture each ID)
- **Step 4**: GET all 3 objects using captured IDs
- **Step 5**: DELETE all 3 objects using captured IDs

**Use Case**: Batch operations, bulk processing

### Chain 3: Conditional Updates
**Flow:** Create → Get Current Data → Calculate → Update
- **Step 1**: Create product with initial price
- **Step 2**: GET current price and storage
- **Step 3**: Calculate new price (10% increase), UPDATE
- **Step 4**: Verify updated values
- **Step 5**: Cleanup

**Use Case**: Dynamic pricing, inventory management

### Chain 4: Parent-Child Relationships
**Flow:** Create Parent → Create Children → Update Parent with Child IDs
- **Step 1**: Create parent bundle
- **Step 2-4**: Create 3 child products (MacBook, Keyboard, Mouse)
- **Step 5**: Update parent with all child IDs and total price
- **Step 6**: GET complete bundle with all items

**Use Case**: Product bundles, order line items, hierarchical data

### Chain 5: Sequential Updates with Version Tracking
**Flow:** Create v1.0 → Update to v2.0 → Update to v3.0
- Each update uses data from previous response
- Tracks version history and update count
- Links previous version in each update

**Use Case**: Version control, audit trails, change tracking

### Chain 6: Dynamic Order Processing
**Flow:** Create Products → Create Order → Update Status
- **Step 1-2**: Create products with prices
- **Step 3**: Create order with product IDs and calculated totals
- **Step 4**: Update order status to 'processing'
- **Step 5**: Update order status to 'completed'

**Use Case**: E-commerce order flows, shopping cart checkout

### Chain 7: Validation Flow
**Flow:** Create → Validate → Update → Re-validate
- Create object with initial state
- Validate initial state
- Update specific fields
- Re-validate to confirm changes

**Use Case**: Data integrity testing, state verification

### Chain 8: Error Handling
**Flow:** Create → Verify → Attempt Invalid Update → Verify Unchanged
- Create object
- Store original state
- Attempt invalid update (should fail)
- Verify object remains unchanged

**Use Case**: Data protection, error recovery testing

## Running the Tests

### Run All Chaining Tests
```bash
cd enterprise-karate-framework
mvn test -Dtest=ApiChainingRunner
```

### Run Specific Chain Scenario
```bash
# Chain 1: Basic CRUD
mvn test -Dkarate.options="classpath:features/api/restful-api/api-chaining.feature:12"

# Chain 2: Multiple Objects
mvn test -Dkarate.options="classpath:features/api/restful-api/api-chaining.feature:60"

# Chain 3: Conditional Updates
mvn test -Dkarate.options="classpath:features/api/restful-api/api-chaining.feature:140"

# Chain 4: Parent-Child
mvn test -Dkarate.options="classpath:features/api/restful-api/api-chaining.feature:195"

# Chain 5: Sequential Updates
mvn test -Dkarate.options="classpath:features/api/restful-api/api-chaining.feature:310"

# Chain 6: Order Processing
mvn test -Dkarate.options="classpath:features/api/restful-api/api-chaining.feature:390"

# Chain 7: Validation Flow
mvn test -Dkarate.options="classpath:features/api/restful-api/api-chaining.feature:522"

# Chain 8: Error Handling
mvn test -Dkarate.options="classpath:features/api/restful-api/api-chaining.feature:589"
```

### Run Only Smoke Chain Tests
```bash
mvn test -Dtest=ApiChainingRunner#testApiChainingSmoke
```

## Key Patterns

### Pattern 1: Capture ID from Response
```gherkin
When method post
Then status 200
* def createdId = response.id
```

### Pattern 2: Use Captured ID in Next Call
```gherkin
Given path '/objects', createdId
When method get
```

### Pattern 3: Extract Multiple Values
```gherkin
* def productId = response.id
* def productPrice = response.data.price
* def productQty = response.data.quantity
```

### Pattern 4: Calculate from Previous Response
```gherkin
* def currentPrice = response.data.price
* def newPrice = currentPrice * 1.10
```

### Pattern 5: Build Array of IDs
```gherkin
* def id1 = response.id
# ... create more objects ...
* def id2 = response.id
* def id3 = response.id

# Use in query params
And param id = id1
And param id = id2
And param id = id3
```

### Pattern 6: Store Complete Response
```gherkin
* def originalState = response
# ... perform operations ...
# Later compare with originalState
```

## Example Output

```
✓ STEP 1: Created Object with ID: ff8081817b20e352017b20e8b7b80001
✓ STEP 2: Retrieved Object ID: ff8081817b20e352017b20e8b7b80001
✓ STEP 3: Updated Object ID: ff8081817b20e352017b20e8b7b80001
✓ STEP 4: Deleted Object ID: ff8081817b20e352017b20e8b7b80001
```

## Best Practices

1. **Always Validate IDs**
   ```gherkin
   And match response.id == createdId
   ```

2. **Print Step Progress**
   ```gherkin
   * print '✓ STEP 1: Created Object ID:', createdId
   ```

3. **Clean Up After Tests**
   ```gherkin
   # Delete created objects at the end
   Given path '/objects', createdId
   When method delete
   ```

4. **Use Descriptive Variable Names**
   ```gherkin
   * def parentId = response.id
   * def child1Id = response.id
   ```

5. **Validate Each Step**
   ```gherkin
   Then status 200
   And match response.id == '#present'
   ```

## Common Variables Used

- `createdId` - ID of newly created object
- `objectId` - Generic object ID
- `parentId` - Parent object ID
- `child1Id`, `child2Id` - Child object IDs
- `orderId` - Order ID
- `productId` - Product ID
- `currentPrice` - Price from response
- `newPrice` - Calculated price
- `totalPrice` - Sum of prices

## Troubleshooting

### Issue: ID not captured
**Solution**: Ensure status is 200 before capturing ID
```gherkin
Then status 200
And match response.id == '#present'
* def objectId = response.id
```

### Issue: Chain breaks on error
**Solution**: Validate each step before proceeding
```gherkin
Then status 200
And match response.id == '#present'
# Only continue if above passes
```

### Issue: Objects not cleaned up
**Solution**: Always delete created objects
```gherkin
# At end of scenario
Given path '/objects', createdId
When method delete
```

## Benefits of API Chaining Tests

✅ Tests real-world workflows
✅ Validates data flow between APIs
✅ Tests API dependencies
✅ Ensures data consistency
✅ Covers end-to-end scenarios
✅ Identifies integration issues
✅ Tests error propagation

## Sequential vs Parallel Execution

**Sequential (Recommended for Chaining)**
```bash
mvn test -Dtest=ApiChainingRunner  # Uses parallel(1)
```

**Why Sequential?**
- Maintains data consistency
- Each step depends on previous
- Avoids race conditions
- Easier to debug

---

**Framework**: Enterprise Karate Framework
**Test Type**: Integration / E2E
**Execution**: Sequential
**Coverage**: 8 Complete Workflows
