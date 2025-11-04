@smoke @regression
Feature: RESTful API - POST Create Objects
  Test POST requests to create new objects at https://api.restful-api.dev/objects

  Background:
    * url 'https://api.restful-api.dev'
    * header Accept = 'application/json'
    * header Content-Type = 'application/json'
    * def TestDataGen = Java.type('com.enterprise.utils.TestDataGenerator')

  @smoke @create @post
  Scenario: POST - Create Apple MacBook Pro 16 object
    * def requestPayload =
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
    And request requestPayload
    When method post
    Then status 200
    And match response.id == '#present'
    And match response.name == 'Apple MacBook Pro 16'
    And match response.data.year == 2019
    And match response.data.price == 1849.99
    And match response.data['CPU model'] == 'Intel Core i9'
    And match response.data['Hard disk size'] == '1 TB'
    And match response.createdAt == '#present'
    And match responseTime < 3000
    * print 'Created Object ID:', response.id
    * print 'Created At:', response.createdAt
    * print 'Full Response:', response

  @regression @create @post
  Scenario: POST - Create MacBook and verify it exists
    * def requestPayload =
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
    # Create the object
    Given path '/objects'
    And request requestPayload
    When method post
    Then status 200
    * def createdId = response.id
    * print 'Step 1 - Created Object ID:', createdId

    # Verify by retrieving it
    Given path '/objects', createdId
    When method get
    Then status 200
    And match response.id == createdId
    And match response.name == 'Apple MacBook Pro 16'
    And match response.data.year == 2019
    And match response.data.price == 1849.99
    * print 'Step 2 - Verified Object Exists'

  @regression @create @post
  Scenario: POST - Create MacBook with different year
    * def currentYear = 2024
    * def requestPayload =
      """
      {
         "name": "Apple MacBook Pro 16",
         "data": {
            "year": #(currentYear),
            "price": 2499.99,
            "CPU model": "Apple M3 Pro",
            "Hard disk size": "1 TB"
         }
      }
      """
    Given path '/objects'
    And request requestPayload
    When method post
    Then status 200
    And match response.data.year == currentYear
    And match response.data.price == 2499.99
    And match response.data['CPU model'] == 'Apple M3 Pro'
    * print 'Created with Year:', currentYear

  @regression @create @post
  Scenario: POST - Create multiple MacBook configurations
    # Configuration 1: Base Model
    * def macbook1 =
      """
      {
         "name": "Apple MacBook Pro 16 - Base",
         "data": {
            "year": 2019,
            "price": 1849.99,
            "CPU model": "Intel Core i9",
            "Hard disk size": "1 TB"
         }
      }
      """
    Given path '/objects'
    And request macbook1
    When method post
    Then status 200
    * def id1 = response.id

    # Configuration 2: Upgraded Model
    * def macbook2 =
      """
      {
         "name": "Apple MacBook Pro 16 - Upgraded",
         "data": {
            "year": 2023,
            "price": 2899.99,
            "CPU model": "Apple M2 Max",
            "Hard disk size": "2 TB"
         }
      }
      """
    Given path '/objects'
    And request macbook2
    When method post
    Then status 200
    * def id2 = response.id

    # Verify both exist
    Given path '/objects'
    And param id = id1
    And param id = id2
    When method get
    Then status 200
    And match response == '#[2]'
    And match response[*].name contains 'Base'
    And match response[*].name contains 'Upgraded'
    * print 'Created Multiple MacBooks:', id1, id2

  @regression @create @post @dynamic
  Scenario: POST - Create MacBook with dynamic test data
    * def randomPrice = TestDataGen.generatePrice(1500.0, 3000.0)
    * def timestamp = TestDataGen.getCurrentTimestamp()
    * def requestPayload =
      """
      {
         "name": "Apple MacBook Pro 16 - Test #(timestamp)",
         "data": {
            "year": 2019,
            "price": #(randomPrice),
            "CPU model": "Intel Core i9",
            "Hard disk size": "1 TB",
            "testId": "#(timestamp)"
         }
      }
      """
    Given path '/objects'
    And request requestPayload
    When method post
    Then status 200
    And match response.data.price == randomPrice
    And match response.data.testId == timestamp + ''
    * print 'Created with Dynamic Data - Price:', randomPrice

  @regression @create @post @validation
  Scenario: POST - Validate response schema
    * def requestPayload =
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
    And request requestPayload
    When method post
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
          'Hard disk size': '#string'
        },
        createdAt: '#string'
      }
      """

  @regression @create @post @read
  Scenario: POST - Create MacBook from external JSON file
    * def requestPayload = read('classpath:data/payloads/macbook-create.json')
    Given path '/objects'
    And request requestPayload
    When method post
    Then status 200
    And match response.name == requestPayload.name
    And match response.data == requestPayload.data
    * print 'Created from External File'

  @regression @create @post @update
  Scenario: POST then UPDATE - Complete workflow
    # Step 1: Create
    * def requestPayload =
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
    And request requestPayload
    When method post
    Then status 200
    * def createdId = response.id
    * print 'Step 1 - Created:', createdId

    # Step 2: Update the price
    * def updatePayload =
      """
      {
         "name": "Apple MacBook Pro 16 - Updated",
         "data": {
            "year": 2019,
            "price": 1649.99,
            "CPU model": "Intel Core i9",
            "Hard disk size": "1 TB",
            "discounted": true
         }
      }
      """
    Given path '/objects', createdId
    And request updatePayload
    When method put
    Then status 200
    And match response.data.price == 1649.99
    And match response.data.discounted == true
    * print 'Step 2 - Updated Price to:', response.data.price

  @regression @create @post @delete
  Scenario: POST then DELETE - Complete lifecycle
    # Create
    * def requestPayload =
      """
      {
         "name": "Apple MacBook Pro 16 - Temp",
         "data": {
            "year": 2019,
            "price": 1849.99,
            "CPU model": "Intel Core i9",
            "Hard disk size": "1 TB"
         }
      }
      """
    Given path '/objects'
    And request requestPayload
    When method post
    Then status 200
    * def createdId = response.id
    * print 'Created Temp Object:', createdId

    # Delete
    Given path '/objects', createdId
    When method delete
    Then status 200
    And match response.message == '#present'
    * print 'Deleted Object:', createdId

  @regression @create @post @negative
  Scenario: POST - Create with missing name field
    * def invalidPayload =
      """
      {
         "data": {
            "year": 2019,
            "price": 1849.99
         }
      }
      """
    Given path '/objects'
    And request invalidPayload
    When method post
    Then status 400
    * print 'Expected Error:', response

  @regression @create @post @negative
  Scenario: POST - Create with empty payload
    * def emptyPayload = {}
    Given path '/objects'
    And request emptyPayload
    When method post
    Then status 400
    * print 'Expected Error for Empty Payload'

  @regression @create @post @negative
  Scenario: POST - Create with null values
    * def nullPayload =
      """
      {
         "name": null,
         "data": null
      }
      """
    Given path '/objects'
    And request nullPayload
    When method post
    Then status 400

  @regression @create @post @performance
  Scenario: POST - Performance test for object creation
    * def requestPayload =
      """
      {
         "name": "Apple MacBook Pro 16 - Performance Test",
         "data": {
            "year": 2019,
            "price": 1849.99,
            "CPU model": "Intel Core i9",
            "Hard disk size": "1 TB"
         }
      }
      """
    Given path '/objects'
    And request requestPayload
    When method post
    Then status 200
    And assert responseTime < 2000
    * print 'Response Time:', responseTime, 'ms'
    * assert responseTime < 2000

  @regression @create @post @batch
  Scenario: POST - Create 5 MacBooks in sequence
    * def results = []
    * def count = 5

    # Create 5 objects
    * def fun = function(i){ return { name: 'MacBook ' + i, data: { year: 2019, price: 1849.99 } } }
    * def payloads = karate.repeat(count, fun)

    * def createObject =
      """
      function(payload) {
        var result = karate.call('classpath:features/api/restful-api/helper-create-object.feature', payload);
        return result.objectId;
      }
      """

    Given path '/objects'
    And request payloads[0]
    When method post
    Then status 200
    * def id1 = response.id

    Given path '/objects'
    And request payloads[1]
    When method post
    Then status 200
    * def id2 = response.id

    Given path '/objects'
    And request payloads[2]
    When method post
    Then status 200
    * def id3 = response.id

    * print 'Created Multiple Objects:', id1, id2, id3

  @regression @create @post @headers
  Scenario: POST - Validate request and response headers
    * def requestPayload =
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
    And request requestPayload
    When method post
    Then status 200
    And match responseHeaders['Content-Type'][0] contains 'application/json'
    * print 'Response Headers:', responseHeaders
