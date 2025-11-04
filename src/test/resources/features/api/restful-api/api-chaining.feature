@smoke @regression @chain
Feature: API Chaining - Complete Workflows
  Test scenarios where API responses are chained together
  One API's response (like ID) is used in subsequent API calls

  Background:
    * url 'https://api.restful-api.dev'
    * header Accept = 'application/json'
    * header Content-Type = 'application/json'
    * def TestDataGen = Java.type('com.enterprise.utils.TestDataGenerator')

  @smoke @chain @crud
  Scenario: Chain 1 - Create → Read → Update → Delete
    # STEP 1: CREATE - Get ID from response
    * def createPayload =
      """
      {
         "name": "Apple MacBook Pro 16",
         "data": {
            "year": 2019,
            "price": 1849.99,
            "CPU model": "Intel Core i9",
            "Hard disk size": "1 TB"
         }
      }
      """
    Given path '/objects'
    And request createPayload
    When method post
    Then status 200
    And match response.id == '#present'
    * def createdId = response.id
    * def createdName = response.name
    * print '✓ STEP 1: Created Object with ID:', createdId

    # STEP 2: READ - Use ID from Step 1
    Given path '/objects', createdId
    When method get
    Then status 200
    And match response.id == createdId
    And match response.name == createdName
    * print '✓ STEP 2: Retrieved Object ID:', createdId

    # STEP 3: UPDATE - Use ID from Step 1
    * def updatePayload =
      """
      {
         "name": "Apple MacBook Pro 16 - Updated",
         "data": {
            "year": 2019,
            "price": 2049.99,
            "CPU model": "Intel Core i9",
            "Hard disk size": "1 TB",
            "color": "silver"
         }
      }
      """
    Given path '/objects', createdId
    And request updatePayload
    When method put
    Then status 200
    And match response.id == createdId
    And match response.data.price == 2049.99
    * print '✓ STEP 3: Updated Object ID:', createdId

    # STEP 4: DELETE - Use ID from Step 1
    Given path '/objects', createdId
    When method delete
    Then status 200
    * print '✓ STEP 4: Deleted Object ID:', createdId

  @regression @chain @multiple
  Scenario: Chain 2 - Create Multiple Objects → Get All by IDs → Delete All
    * def objectIds = []

    # STEP 1: CREATE First Object
    * def object1 =
      """
      {
         "name": "iPhone 14 Pro",
         "data": {
            "year": 2023,
            "price": 999.99,
            "color": "Deep Purple"
         }
      }
      """
    Given path '/objects'
    And request object1
    When method post
    Then status 200
    * def id1 = response.id
    * print '✓ STEP 1: Created iPhone ID:', id1

    # STEP 2: CREATE Second Object
    * def object2 =
      """
      {
         "name": "iPad Pro 12.9",
         "data": {
            "year": 2023,
            "price": 1099.99,
            "storage": "256 GB"
         }
      }
      """
    Given path '/objects'
    And request object2
    When method post
    Then status 200
    * def id2 = response.id
    * print '✓ STEP 2: Created iPad ID:', id2

    # STEP 3: CREATE Third Object
    * def object3 =
      """
      {
         "name": "MacBook Air M2",
         "data": {
            "year": 2023,
            "price": 1199.99,
            "chip": "M2"
         }
      }
      """
    Given path '/objects'
    And request object3
    When method post
    Then status 200
    * def id3 = response.id
    * print '✓ STEP 3: Created MacBook ID:', id3

    # STEP 4: GET ALL THREE Objects by IDs (Chain IDs from previous calls)
    Given path '/objects'
    And param id = id1
    And param id = id2
    And param id = id3
    When method get
    Then status 200
    And match response == '#[3]'
    And match response[*].id contains [id1, id2, id3]
    * print '✓ STEP 4: Retrieved All 3 Objects'

    # STEP 5: DELETE All Objects (Use IDs from Step 1, 2, 3)
    Given path '/objects', id1
    When method delete
    Then status 200
    * print '✓ STEP 5a: Deleted iPhone ID:', id1

    Given path '/objects', id2
    When method delete
    Then status 200
    * print '✓ STEP 5b: Deleted iPad ID:', id2

    Given path '/objects', id3
    When method delete
    Then status 200
    * print '✓ STEP 5c: Deleted MacBook ID:', id3

  @regression @chain @conditional
  Scenario: Chain 3 - Create → Get → Update Based on Current Data
    # STEP 1: CREATE Object
    * def createPayload =
      """
      {
         "name": "Samsung Galaxy S23",
         "data": {
            "year": 2023,
            "price": 799.99,
            "storage": "128 GB"
         }
      }
      """
    Given path '/objects'
    And request createPayload
    When method post
    Then status 200
    * def objectId = response.id
    * print '✓ STEP 1: Created Galaxy with ID:', objectId

    # STEP 2: GET Current Data
    Given path '/objects', objectId
    When method get
    Then status 200
    * def currentPrice = response.data.price
    * def currentStorage = response.data.storage
    * print '✓ STEP 2: Current Price:', currentPrice, 'Storage:', currentStorage

    # STEP 3: UPDATE - Calculate new price (10% increase)
    * def newPrice = currentPrice * 1.10
    * def updatePayload =
      """
      {
         "name": "Samsung Galaxy S23 Ultra",
         "data": {
            "year": 2023,
            "price": #(newPrice),
            "storage": "256 GB"
         }
      }
      """
    Given path '/objects', objectId
    And request updatePayload
    When method put
    Then status 200
    And match response.data.price == newPrice
    * print '✓ STEP 3: Updated Price from', currentPrice, 'to', newPrice

    # STEP 4: VERIFY Update
    Given path '/objects', objectId
    When method get
    Then status 200
    And match response.data.price == newPrice
    And match response.data.storage == '256 GB'
    * print '✓ STEP 4: Verified Update'

    # STEP 5: CLEANUP
    Given path '/objects', objectId
    When method delete
    Then status 200
    * print '✓ STEP 5: Cleaned up Object'

  @regression @chain @nested
  Scenario: Chain 4 - Create Parent → Create Children → Update Parent with Children IDs
    # STEP 1: CREATE Parent Product
    * def parentProduct =
      """
      {
         "name": "MacBook Pro Bundle",
         "data": {
            "type": "bundle",
            "totalPrice": 0
         }
      }
      """
    Given path '/objects'
    And request parentProduct
    When method post
    Then status 200
    * def parentId = response.id
    * print '✓ STEP 1: Created Parent Bundle ID:', parentId

    # STEP 2: CREATE Child Product 1
    * def child1 =
      """
      {
         "name": "MacBook Pro 16",
         "data": {
            "parentId": "#(parentId)",
            "price": 2499.99,
            "type": "laptop"
         }
      }
      """
    Given path '/objects'
    And request child1
    When method post
    Then status 200
    * def child1Id = response.id
    * def child1Price = response.data.price
    * print '✓ STEP 2: Created Child 1 (MacBook) ID:', child1Id

    # STEP 3: CREATE Child Product 2
    * def child2 =
      """
      {
         "name": "Magic Keyboard",
         "data": {
            "parentId": "#(parentId)",
            "price": 149.99,
            "type": "accessory"
         }
      }
      """
    Given path '/objects'
    And request child2
    When method post
    Then status 200
    * def child2Id = response.id
    * def child2Price = response.data.price
    * print '✓ STEP 3: Created Child 2 (Keyboard) ID:', child2Id

    # STEP 4: CREATE Child Product 3
    * def child3 =
      """
      {
         "name": "Magic Mouse",
         "data": {
            "parentId": "#(parentId)",
            "price": 99.99,
            "type": "accessory"
         }
      }
      """
    Given path '/objects'
    And request child3
    When method post
    Then status 200
    * def child3Id = response.id
    * def child3Price = response.data.price
    * print '✓ STEP 4: Created Child 3 (Mouse) ID:', child3Id

    # STEP 5: UPDATE Parent with all Children IDs and Total Price
    * def totalPrice = child1Price + child2Price + child3Price
    * def updateParent =
      """
      {
         "name": "MacBook Pro Complete Bundle",
         "data": {
            "type": "bundle",
            "childIds": ["#(child1Id)", "#(child2Id)", "#(child3Id)"],
            "totalPrice": #(totalPrice)
         }
      }
      """
    Given path '/objects', parentId
    And request updateParent
    When method put
    Then status 200
    And match response.data.childIds contains [child1Id, child2Id, child3Id]
    And match response.data.totalPrice == totalPrice
    * print '✓ STEP 5: Updated Parent with Children IDs and Total:', totalPrice

    # STEP 6: GET Complete Bundle (Parent with Children IDs)
    Given path '/objects'
    And param id = parentId
    And param id = child1Id
    And param id = child2Id
    And param id = child3Id
    When method get
    Then status 200
    And match response == '#[4]'
    * print '✓ STEP 6: Retrieved Complete Bundle with all items'

  @regression @chain @sequence
  Scenario: Chain 5 - Sequential Updates Using Previous Response Data
    # STEP 1: CREATE Base Product
    * def initialPrice = 999.99
    * def createPayload =
      """
      {
         "name": "Product Version 1.0",
         "data": {
            "version": "1.0",
            "price": #(initialPrice),
            "updateCount": 0
         }
      }
      """
    Given path '/objects'
    And request createPayload
    When method post
    Then status 200
    * def productId = response.id
    * def currentVersion = response.data.version
    * def updateCount = response.data.updateCount
    * print '✓ STEP 1: Created Product ID:', productId, 'Version:', currentVersion

    # STEP 2: UPDATE to Version 2.0 (Use data from previous response)
    * def newVersion = '2.0'
    * def newUpdateCount = updateCount + 1
    * def update1 =
      """
      {
         "name": "Product Version #(newVersion)",
         "data": {
            "version": "#(newVersion)",
            "price": 1099.99,
            "updateCount": #(newUpdateCount),
            "previousVersion": "#(currentVersion)"
         }
      }
      """
    Given path '/objects', productId
    And request update1
    When method put
    Then status 200
    * def currentVersion = response.data.version
    * def updateCount = response.data.updateCount
    * print '✓ STEP 2: Updated to Version:', currentVersion, 'Update Count:', updateCount

    # STEP 3: UPDATE to Version 3.0 (Use data from Step 2)
    * def newVersion = '3.0'
    * def newUpdateCount = updateCount + 1
    * def update2 =
      """
      {
         "name": "Product Version #(newVersion)",
         "data": {
            "version": "#(newVersion)",
            "price": 1199.99,
            "updateCount": #(newUpdateCount),
            "previousVersion": "#(currentVersion)"
         }
      }
      """
    Given path '/objects', productId
    And request update2
    When method put
    Then status 200
    * def currentVersion = response.data.version
    * def updateCount = response.data.updateCount
    * print '✓ STEP 3: Updated to Version:', currentVersion, 'Update Count:', updateCount

    # STEP 4: VERIFY Final State
    Given path '/objects', productId
    When method get
    Then status 200
    And match response.data.version == '3.0'
    And match response.data.updateCount == 2
    And match response.data.previousVersion == '2.0'
    * print '✓ STEP 4: Verified Final State - Version:', response.data.version

  @regression @chain @dynamic
  Scenario: Chain 6 - Create Order with Dynamic Line Items
    * def orderNumber = 'ORD-' + TestDataGen.getCurrentTimestamp()

    # STEP 1: CREATE Product 1
    * def product1 =
      """
      {
         "name": "iPhone 14 Pro",
         "data": {
            "price": 999.99,
            "quantity": 2
         }
      }
      """
    Given path '/objects'
    And request product1
    When method post
    Then status 200
    * def product1Id = response.id
    * def product1Price = response.data.price
    * def product1Qty = response.data.quantity
    * def product1Total = product1Price * product1Qty
    * print '✓ STEP 1: Created Product 1 ID:', product1Id, 'Total:', product1Total

    # STEP 2: CREATE Product 2
    * def product2 =
      """
      {
         "name": "AirPods Pro",
         "data": {
            "price": 249.99,
            "quantity": 1
         }
      }
      """
    Given path '/objects'
    And request product2
    When method post
    Then status 200
    * def product2Id = response.id
    * def product2Price = response.data.price
    * def product2Qty = response.data.quantity
    * def product2Total = product2Price * product2Qty
    * print '✓ STEP 2: Created Product 2 ID:', product2Id, 'Total:', product2Total

    # STEP 3: CREATE Order with Product IDs and Calculated Total
    * def orderTotal = product1Total + product2Total
    * def orderPayload =
      """
      {
         "name": "Order #(orderNumber)",
         "data": {
            "orderNumber": "#(orderNumber)",
            "items": [
               {
                  "productId": "#(product1Id)",
                  "quantity": #(product1Qty),
                  "price": #(product1Price),
                  "total": #(product1Total)
               },
               {
                  "productId": "#(product2Id)",
                  "quantity": #(product2Qty),
                  "price": #(product2Price),
                  "total": #(product2Total)
               }
            ],
            "orderTotal": #(orderTotal),
            "status": "pending"
         }
      }
      """
    Given path '/objects'
    And request orderPayload
    When method post
    Then status 200
    * def orderId = response.id
    And match response.data.orderTotal == orderTotal
    * print '✓ STEP 3: Created Order ID:', orderId, 'Total:', orderTotal

    # STEP 4: UPDATE Order Status to 'processing'
    * def statusUpdate =
      """
      {
         "name": "Order #(orderNumber)",
         "data": {
            "orderNumber": "#(orderNumber)",
            "items": #(response.data.items),
            "orderTotal": #(orderTotal),
            "status": "processing"
         }
      }
      """
    Given path '/objects', orderId
    And request statusUpdate
    When method put
    Then status 200
    And match response.data.status == 'processing'
    * print '✓ STEP 4: Updated Order Status to processing'

    # STEP 5: UPDATE Order Status to 'completed'
    Given path '/objects', orderId
    When method get
    Then status 200
    * def currentOrderData = response.data

    * def finalUpdate =
      """
      {
         "name": "Order #(orderNumber)",
         "data": {
            "orderNumber": "#(orderNumber)",
            "items": #(currentOrderData.items),
            "orderTotal": #(orderTotal),
            "status": "completed"
         }
      }
      """
    Given path '/objects', orderId
    And request finalUpdate
    When method put
    Then status 200
    And match response.data.status == 'completed'
    * print '✓ STEP 5: Updated Order Status to completed'

  @regression @chain @validation
  Scenario: Chain 7 - Create → Validate → Update → Re-validate
    # STEP 1: CREATE with Initial Data
    * def createPayload =
      """
      {
         "name": "Test Product",
         "data": {
            "price": 100.00,
            "stock": 50,
            "status": "active"
         }
      }
      """
    Given path '/objects'
    And request createPayload
    When method post
    Then status 200
    * def productId = response.id
    * def initialPrice = response.data.price
    * def initialStock = response.data.stock
    * print '✓ STEP 1: Created Product ID:', productId

    # STEP 2: VALIDATE Initial State
    Given path '/objects', productId
    When method get
    Then status 200
    And match response.data.price == 100.00
    And match response.data.stock == 50
    And match response.data.status == 'active'
    * print '✓ STEP 2: Validated Initial State'

    # STEP 3: UPDATE Stock (Reduce by 10)
    * def newStock = initialStock - 10
    * def updatePayload =
      """
      {
         "name": "Test Product",
         "data": {
            "price": #(initialPrice),
            "stock": #(newStock),
            "status": "active",
            "lastUpdated": "#(TestDataGen.getCurrentTimestamp())"
         }
      }
      """
    Given path '/objects', productId
    And request updatePayload
    When method put
    Then status 200
    * print '✓ STEP 3: Updated Stock to:', newStock

    # STEP 4: RE-VALIDATE Updated State
    Given path '/objects', productId
    When method get
    Then status 200
    And match response.data.stock == newStock
    And match response.data.lastUpdated == '#present'
    * print '✓ STEP 4: Re-validated Updated State'

  @regression @chain @error-handling
  Scenario: Chain 8 - Create → Verify → Attempt Invalid Update → Verify Unchanged
    # STEP 1: CREATE Object
    * def createPayload =
      """
      {
         "name": "Protected Product",
         "data": {
            "price": 500.00,
            "protected": true
         }
      }
      """
    Given path '/objects'
    And request createPayload
    When method post
    Then status 200
    * def productId = response.id
    * def originalPrice = response.data.price
    * print '✓ STEP 1: Created Protected Product ID:', productId

    # STEP 2: GET and Store Original State
    Given path '/objects', productId
    When method get
    Then status 200
    * def originalState = response
    * print '✓ STEP 2: Stored Original State'

    # STEP 3: Attempt Invalid Update (empty payload)
    * def invalidPayload = {}
    Given path '/objects', productId
    And request invalidPayload
    When method put
    Then status 400
    * print '✓ STEP 3: Invalid Update Rejected (Expected)'

    # STEP 4: VERIFY Object Unchanged
    Given path '/objects', productId
    When method get
    Then status 200
    And match response.data.price == originalPrice
    * print '✓ STEP 4: Verified Object Unchanged After Invalid Update'
