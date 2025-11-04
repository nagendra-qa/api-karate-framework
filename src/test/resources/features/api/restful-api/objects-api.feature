@smoke @regression
Feature: RESTful API - Objects Management
  Testing against real public API: https://api.restful-api.dev/objects
  This API provides CRUD operations for managing objects/devices

  Background:
    * url 'https://api.restful-api.dev'
    * header Accept = 'application/json'
    * header Content-Type = 'application/json'

  @smoke @read @single
  Scenario: Get single object by ID
    Given path '/objects/3'
    When method get
    Then status 200
    And match response.id == '3'
    And match response.name == '#string'
    And match response.data == '#present'
    And match responseTime < 3000
    * print 'Retrieved Object:', response

  @smoke @read @multiple
  Scenario: Get specific objects by multiple IDs using query parameters
    Given path '/objects'
    And param id = 3
    And param id = 5
    And param id = 10
    When method get
    Then status 200
    And match response == '#array'
    And match response == '#[3]'
    And match each response[*].id == '#string'
    And match response[*].id contains ['3', '5', '10']
    And match responseTime < 3000
    * print 'Retrieved Objects:', response

  @smoke @read @all
  Scenario: Get all objects with pagination
    Given path '/objects'
    When method get
    Then status 200
    And match response == '#array'
    And match response == '#[13]'
    And match each response contains { id: '#string', name: '#string' }
    And match responseTime < 3000
    * print 'Total Objects:', response.length

  @regression @create
  Scenario: Create a new object
    * def TestDataGen = Java.type('com.enterprise.utils.TestDataGenerator')
    * def deviceName = 'Apple ' + TestDataGen.generateAlphanumeric(5)
    * def newObject =
      """
      {
        "name": "#(deviceName)",
        "data": {
          "year": 2023,
          "price": 1999.99,
          "CPU model": "Apple M2 Pro",
          "Hard disk size": "1 TB"
        }
      }
      """
    Given path '/objects'
    And request newObject
    When method post
    Then status 200
    And match response.id == '#present'
    And match response.name == deviceName
    And match response.data.year == 2023
    And match response.data.price == 1999.99
    And match response.createdAt == '#present'
    * def createdId = response.id
    * print 'Created Object ID:', createdId

  @regression @update @full
  Scenario: Update object completely (PUT)
    # First create an object
    * def TestDataGen = Java.type('com.enterprise.utils.TestDataGenerator')
    * def newObject =
      """
      {
        "name": "Test Device",
        "data": {
          "year": 2023,
          "price": 999.99
        }
      }
      """
    Given path '/objects'
    And request newObject
    When method post
    Then status 200
    * def createdId = response.id

    # Now update it completely
    * def updateObject =
      """
      {
        "name": "Updated Device Name",
        "data": {
          "year": 2024,
          "price": 1299.99,
          "CPU model": "Apple M3",
          "Hard disk size": "2 TB",
          "color": "Silver"
        }
      }
      """
    Given path '/objects', createdId
    And request updateObject
    When method put
    Then status 200
    And match response.id == createdId
    And match response.name == 'Updated Device Name'
    And match response.data.year == 2024
    And match response.data.price == 1299.99
    And match response.updatedAt == '#present'
    * print 'Updated Object:', response

  @regression @update @partial
  Scenario: Partially update object (PATCH)
    # First create an object
    * def newObject =
      """
      {
        "name": "Test Device for Patch",
        "data": {
          "year": 2023,
          "price": 999.99,
          "color": "Black"
        }
      }
      """
    Given path '/objects'
    And request newObject
    When method post
    Then status 200
    * def createdId = response.id

    # Now partially update only the price
    * def patchObject =
      """
      {
        "name": "Patched Device",
        "data": {
          "price": 1499.99,
          "color": "Space Gray"
        }
      }
      """
    Given path '/objects', createdId
    And request patchObject
    When method patch
    Then status 200
    And match response.id == createdId
    And match response.name == 'Patched Device'
    And match response.data.price == 1499.99
    And match response.data.color == 'Space Gray'
    And match response.updatedAt == '#present'
    * print 'Patched Object:', response

  @regression @delete
  Scenario: Delete an object
    # First create an object
    * def newObject =
      """
      {
        "name": "Device to Delete",
        "data": {
          "year": 2023,
          "price": 799.99
        }
      }
      """
    Given path '/objects'
    And request newObject
    When method post
    Then status 200
    * def createdId = response.id

    # Now delete it
    Given path '/objects', createdId
    When method delete
    Then status 200
    And match response.message contains 'has been deleted'

  @regression @negative @notfound
  Scenario: Get non-existent object - should return 404
    Given path '/objects/999999999'
    When method get
    Then status 404
    And match response.error == '#present'
    * print 'Error Response:', response

  @regression @negative @invalid
  Scenario: Create object with empty data - should fail
    * def invalidObject = {}
    Given path '/objects'
    And request invalidObject
    When method post
    Then status 400

  @regression @validation @schema
  Scenario: Validate response schema for single object
    Given path '/objects/5'
    When method get
    Then status 200
    And match response ==
      """
      {
        id: '#string',
        name: '#string',
        data: '#object'
      }
      """
    And match response.id == '#notnull'
    And match response.name == '#notnull'

  @regression @validation @schema
  Scenario: Validate response schema for multiple objects
    Given path '/objects'
    And param id = 3
    And param id = 5
    When method get
    Then status 200
    And match response == '#array'
    And match each response ==
      """
      {
        id: '#string',
        name: '#string',
        data: '#object'
      }
      """

  @regression @performance
  Scenario: Performance test - Response time should be under 2 seconds
    Given path '/objects'
    And param id = 3
    And param id = 5
    And param id = 10
    When method get
    Then status 200
    And assert responseTime < 2000
    * print 'Response Time:', responseTime, 'ms'

  @regression @data-driven
  Scenario Outline: Get objects with different ID combinations
    Given path '/objects'
    And param id = <id1>
    And param id = <id2>
    When method get
    Then status 200
    And match response == '#array'
    And match response.length == 2
    And match response[*].id contains ['<id1>', '<id2>']

    Examples:
      | id1 | id2 |
      | 1   | 2   |
      | 3   | 4   |
      | 5   | 6   |
      | 7   | 8   |

  @regression @create @multiple
  Scenario: Create multiple objects in sequence
    * def objects = []
    * def TestDataGen = Java.type('com.enterprise.utils.TestDataGenerator')

    # Create first object
    * def object1 =
      """
      {
        "name": "Device 1",
        "data": { "year": 2023, "price": 899.99 }
      }
      """
    Given path '/objects'
    And request object1
    When method post
    Then status 200
    * def id1 = response.id

    # Create second object
    * def object2 =
      """
      {
        "name": "Device 2",
        "data": { "year": 2023, "price": 799.99 }
      }
      """
    Given path '/objects'
    And request object2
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
    * print 'Created IDs:', id1, id2

  @regression @update @delete @workflow
  Scenario: Complete CRUD workflow
    * def TestDataGen = Java.type('com.enterprise.utils.TestDataGenerator')
    * def deviceName = 'Workflow Device ' + TestDataGen.generateAlphanumeric(4)

    # 1. CREATE
    * def createPayload =
      """
      {
        "name": "#(deviceName)",
        "data": {
          "year": 2023,
          "price": 999.99,
          "color": "Black"
        }
      }
      """
    Given path '/objects'
    And request createPayload
    When method post
    Then status 200
    * def objectId = response.id
    * print '1. Created Object ID:', objectId

    # 2. READ
    Given path '/objects', objectId
    When method get
    Then status 200
    And match response.name == deviceName
    And match response.data.price == 999.99
    * print '2. Retrieved Object:', response.name

    # 3. UPDATE
    * def updatePayload =
      """
      {
        "name": "#(deviceName) - Updated",
        "data": {
          "year": 2024,
          "price": 1299.99,
          "color": "Silver"
        }
      }
      """
    Given path '/objects', objectId
    And request updatePayload
    When method put
    Then status 200
    And match response.name contains 'Updated'
    And match response.data.price == 1299.99
    * print '3. Updated Object:', response.name

    # 4. DELETE
    Given path '/objects', objectId
    When method delete
    Then status 200
    And match response.message contains 'deleted'
    * print '4. Deleted Object ID:', objectId

  @regression @retry
  Scenario: Test with retry logic for flaky endpoints
    * configure retry = { count: 3, interval: 1000 }
    Given path '/objects/7'
    When method get
    Then status 200
    And retry until response.id == '7'
    * print 'Retrieved after retry:', response
