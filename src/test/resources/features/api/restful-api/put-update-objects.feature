@smoke @regression
Feature: RESTful API - PUT Update Objects
  Test PUT requests to update existing objects at https://api.restful-api.dev/objects/{id}

  Background:
    * url 'https://api.restful-api.dev'
    * header Accept = 'application/json'
    * header Content-Type = 'application/json'
    * def TestDataGen = Java.type('com.enterprise.utils.TestDataGenerator')

  @smoke @update @put
  Scenario: PUT - Update object ID 7 with MacBook Pro data
    * def updatePayload =
      """
      {
         "name": "Apple MacBook Pro 16",
         "data": {
            "year": 2019,
            "price": 2049.99,
            "CPU model": "Intel Core i9",
            "Hard disk size": "1 TB",
            "color": "silver"
         }
      }
      """
    Given path '/objects/7'
    And request updatePayload
    When method put
    Then status 200
    And match response.id == '7'
    And match response.name == 'Apple MacBook Pro 16'
    And match response.data.year == 2019
    And match response.data.price == 2049.99
    And match response.data['CPU model'] == 'Intel Core i9'
    And match response.data['Hard disk size'] == '1 TB'
    And match response.data.color == 'silver'
    And match response.updatedAt == '#present'
    And match responseTime < 3000
    * print 'Updated Object ID:', response.id
    * print 'Updated At:', response.updatedAt
    * print 'Full Response:', response

  @regression @update @put
  Scenario: PUT - Update object 7 and verify the changes
    # Step 1: Get original object
    Given path '/objects/7'
    When method get
    Then status 200
    * def originalName = response.name
    * print 'Step 1 - Original Name:', originalName

    # Step 2: Update the object
    * def updatePayload =
      """
      {
         "name": "Apple MacBook Pro 16",
         "data": {
            "year": 2019,
            "price": 2049.99,
            "CPU model": "Intel Core i9",
            "Hard disk size": "1 TB",
            "color": "silver"
         }
      }
      """
    Given path '/objects/7'
    And request updatePayload
    When method put
    Then status 200
    * print 'Step 2 - Updated Successfully'

    # Step 3: Verify the update
    Given path '/objects/7'
    When method get
    Then status 200
    And match response.id == '7'
    And match response.name == 'Apple MacBook Pro 16'
    And match response.data.price == 2049.99
    And match response.data.color == 'silver'
    * print 'Step 3 - Verified Update'

  @regression @update @put
  Scenario: PUT - Update object 7 with different price
    * def newPrice = 2549.99
    * def updatePayload =
      """
      {
         "name": "Apple MacBook Pro 16",
         "data": {
            "year": 2019,
            "price": #(newPrice),
            "CPU model": "Intel Core i9",
            "Hard disk size": "1 TB",
            "color": "space gray"
         }
      }
      """
    Given path '/objects/7'
    And request updatePayload
    When method put
    Then status 200
    And match response.data.price == newPrice
    And match response.data.color == 'space gray'
    * print 'Updated with New Price:', newPrice

  @regression @update @put
  Scenario: PUT - Update object 7 from external JSON file
    * def updatePayload = read('classpath:data/payloads/macbook-update.json')
    Given path '/objects/7'
    And request updatePayload
    When method put
    Then status 200
    And match response.name == updatePayload.name
    And match response.data.price == updatePayload.data.price
    And match response.data.color == updatePayload.data.color
    * print 'Updated from External File'

  @regression @update @put @validation
  Scenario: PUT - Validate response schema after update
    * def updatePayload =
      """
      {
         "name": "Apple MacBook Pro 16",
         "data": {
            "year": 2019,
            "price": 2049.99,
            "CPU model": "Intel Core i9",
            "Hard disk size": "1 TB",
            "color": "silver"
         }
      }
      """
    Given path '/objects/7'
    And request updatePayload
    When method put
    Then status 200
    And match response ==
      """
      {
        id: '#string',
        name: '#string',
        data: {
          year: '#number',
          price: '#number',
          'CPU model': '#string',
          'Hard disk size': '#string',
          color: '#string'
        },
        updatedAt: '#string'
      }
      """
    * print 'Schema Validation Passed'

  @regression @update @put @dynamic
  Scenario: PUT - Update object 7 with dynamic test data
    * def randomPrice = TestDataGen.generatePrice(1800.0, 3000.0)
    * def timestamp = TestDataGen.getCurrentTimestamp()
    * def colors = ['silver', 'space gray', 'gold', 'rose gold']
    * def randomColor = colors[Math.floor(Math.random() * colors.length)]
    * def updatePayload =
      """
      {
         "name": "Apple MacBook Pro 16 - Test #(timestamp)",
         "data": {
            "year": 2019,
            "price": #(randomPrice),
            "CPU model": "Intel Core i9",
            "Hard disk size": "1 TB",
            "color": "#(randomColor)",
            "testId": "#(timestamp)"
         }
      }
      """
    Given path '/objects/7'
    And request updatePayload
    When method put
    Then status 200
    And match response.data.price == randomPrice
    And match response.data.color == randomColor
    * print 'Updated with Dynamic Data - Price:', randomPrice, 'Color:', randomColor

  @regression @update @put
  Scenario: PUT - Update object 7 with all available colors
    * def colors = ['silver', 'space gray', 'gold']
    * def results = []

    # Update with silver
    * def payload1 =
      """
      {
         "name": "Apple MacBook Pro 16",
         "data": {
            "year": 2019,
            "price": 2049.99,
            "CPU model": "Intel Core i9",
            "Hard disk size": "1 TB",
            "color": "silver"
         }
      }
      """
    Given path '/objects/7'
    And request payload1
    When method put
    Then status 200
    And match response.data.color == 'silver'

    # Update with space gray
    * def payload2 =
      """
      {
         "name": "Apple MacBook Pro 16",
         "data": {
            "year": 2019,
            "price": 2049.99,
            "CPU model": "Intel Core i9",
            "Hard disk size": "1 TB",
            "color": "space gray"
         }
      }
      """
    Given path '/objects/7'
    And request payload2
    When method put
    Then status 200
    And match response.data.color == 'space gray'

    * print 'Tested Multiple Color Updates'

  @regression @update @put
  Scenario: PUT - Update object 7 with different storage options
    * def storageOptions = ['512 GB', '1 TB', '2 TB', '4 TB']

    # Update with 2 TB
    * def updatePayload =
      """
      {
         "name": "Apple MacBook Pro 16 - 2TB",
         "data": {
            "year": 2019,
            "price": 2549.99,
            "CPU model": "Intel Core i9",
            "Hard disk size": "2 TB",
            "color": "silver"
         }
      }
      """
    Given path '/objects/7'
    And request updatePayload
    When method put
    Then status 200
    And match response.data['Hard disk size'] == '2 TB'
    And match response.data.price == 2549.99
    * print 'Updated Storage to 2 TB'

  @regression @update @put @negative
  Scenario: PUT - Update non-existent object
    * def updatePayload =
      """
      {
         "name": "Apple MacBook Pro 16",
         "data": {
            "year": 2019,
            "price": 2049.99,
            "CPU model": "Intel Core i9",
            "Hard disk size": "1 TB",
            "color": "silver"
         }
      }
      """
    Given path '/objects/999999999'
    And request updatePayload
    When method put
    Then status 404
    And match response.error == '#present'
    * print 'Expected 404 Error:', response

  @regression @update @put @negative
  Scenario: PUT - Update with empty payload
    * def emptyPayload = {}
    Given path '/objects/7'
    And request emptyPayload
    When method put
    Then status 400
    * print 'Expected Error for Empty Payload'

  @regression @update @put @negative
  Scenario: PUT - Update with missing name field
    * def invalidPayload =
      """
      {
         "data": {
            "year": 2019,
            "price": 2049.99
         }
      }
      """
    Given path '/objects/7'
    And request invalidPayload
    When method put
    Then status 400

  @regression @update @put @negative
  Scenario: PUT - Update with null values
    * def nullPayload =
      """
      {
         "name": null,
         "data": null
      }
      """
    Given path '/objects/7'
    And request nullPayload
    When method put
    Then status 400

  @regression @update @put @performance
  Scenario: PUT - Performance test for update operation
    * def updatePayload =
      """
      {
         "name": "Apple MacBook Pro 16 - Performance Test",
         "data": {
            "year": 2019,
            "price": 2049.99,
            "CPU model": "Intel Core i9",
            "Hard disk size": "1 TB",
            "color": "silver"
         }
      }
      """
    Given path '/objects/7'
    And request updatePayload
    When method put
    Then status 200
    And assert responseTime < 2000
    * print 'Response Time:', responseTime, 'ms'

  @regression @update @put @patch
  Scenario: PUT vs PATCH - Full update vs Partial update
    # Full Update (PUT)
    * def fullUpdate =
      """
      {
         "name": "Apple MacBook Pro 16 - Full Update",
         "data": {
            "year": 2019,
            "price": 2049.99,
            "CPU model": "Intel Core i9",
            "Hard disk size": "1 TB",
            "color": "silver"
         }
      }
      """
    Given path '/objects/7'
    And request fullUpdate
    When method put
    Then status 200
    * print 'PUT - Full Update Completed'

    # Partial Update (PATCH)
    * def partialUpdate =
      """
      {
         "name": "Apple MacBook Pro 16 - Partial Update",
         "data": {
            "price": 1999.99,
            "color": "space gray"
         }
      }
      """
    Given path '/objects/7'
    And request partialUpdate
    When method patch
    Then status 200
    * print 'PATCH - Partial Update Completed'

  @regression @update @put @workflow
  Scenario: Complete workflow - Create, Update, Verify, Delete
    # Step 1: Create a new object
    * def createPayload =
      """
      {
         "name": "Apple MacBook Pro 16 - Workflow Test",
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
    * def objectId = response.id
    * print 'Step 1 - Created Object:', objectId

    # Step 2: Update the object
    * def updatePayload =
      """
      {
         "name": "Apple MacBook Pro 16",
         "data": {
            "year": 2019,
            "price": 2049.99,
            "CPU model": "Intel Core i9",
            "Hard disk size": "1 TB",
            "color": "silver"
         }
      }
      """
    Given path '/objects', objectId
    And request updatePayload
    When method put
    Then status 200
    And match response.data.price == 2049.99
    And match response.data.color == 'silver'
    * print 'Step 2 - Updated Object'

    # Step 3: Verify the update
    Given path '/objects', objectId
    When method get
    Then status 200
    And match response.data.color == 'silver'
    * print 'Step 3 - Verified Update'

    # Step 4: Delete the object
    Given path '/objects', objectId
    When method delete
    Then status 200
    * print 'Step 4 - Deleted Object'

  @regression @update @put @headers
  Scenario: PUT - Validate request and response headers
    * def updatePayload =
      """
      {
         "name": "Apple MacBook Pro 16",
         "data": {
            "year": 2019,
            "price": 2049.99,
            "CPU model": "Intel Core i9",
            "Hard disk size": "1 TB",
            "color": "silver"
         }
      }
      """
    Given path '/objects/7'
    And request updatePayload
    When method put
    Then status 200
    And match responseHeaders['Content-Type'][0] contains 'application/json'
    * print 'Response Headers:', responseHeaders

  @regression @update @put @multiple
  Scenario: PUT - Update object 7 multiple times sequentially
    * def updateCount = 3

    # Update 1
    * def update1 =
      """
      {
         "name": "Apple MacBook Pro 16 - Update 1",
         "data": {
            "year": 2019,
            "price": 2049.99,
            "CPU model": "Intel Core i9",
            "Hard disk size": "1 TB",
            "color": "silver"
         }
      }
      """
    Given path '/objects/7'
    And request update1
    When method put
    Then status 200

    # Update 2
    * def update2 =
      """
      {
         "name": "Apple MacBook Pro 16 - Update 2",
         "data": {
            "year": 2020,
            "price": 2249.99,
            "CPU model": "Intel Core i9",
            "Hard disk size": "1 TB",
            "color": "space gray"
         }
      }
      """
    Given path '/objects/7'
    And request update2
    When method put
    Then status 200

    # Update 3
    * def update3 =
      """
      {
         "name": "Apple MacBook Pro 16 - Update 3",
         "data": {
            "year": 2021,
            "price": 2449.99,
            "CPU model": "Intel Core i9",
            "Hard disk size": "2 TB",
            "color": "gold"
         }
      }
      """
    Given path '/objects/7'
    And request update3
    When method put
    Then status 200
    And match response.data.year == 2021
    And match response.data.price == 2449.99
    And match response.data.color == 'gold'
    * print 'Completed', updateCount, 'Updates'
