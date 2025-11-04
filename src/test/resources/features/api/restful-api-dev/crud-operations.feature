@smoke @regression
Feature: Restful API Dev - CRUD Operations
  Complete CRUD operations testing for restful-api.dev

  Background:
    * url 'https://api.restful-api.dev'
    * header Accept = 'application/json'
    * header Content-Type = 'application/json'
    * def TestDataGen = Java.type('com.enterprise.utils.TestDataGenerator')

  @smoke @get
  Scenario: GET - Retrieve all objects
    Given path '/objects'
    When method get
    Then status 200
    And match response == '#array'
    And match responseTime < 5000
    * print 'Total objects:', response.length

  @smoke @create @post
  Scenario: POST - Create a new object
    * def objectName = 'Test Object ' + TestDataGen.getCurrentTimestamp()
    * def requestBody =
      """
      {
        "name": "#(objectName)",
        "data": {
          "year": 2023,
          "price": 1849.99,
          "CPU model": "Intel Core i9",
          "Hard disk size": "1 TB"
        }
      }
      """
    Given path '/objects'
    And request requestBody
    When method post
    Then status 200
    And match response.id == '#present'
    And match response.name == objectName
    And match response.createdAt == '#present'
    And match response.data.year == 2023
    * def createdId = response.id
    * print 'Created object ID:', createdId

  @regression @create @post
  Scenario: POST - Create object and verify it exists
    * def objectName = 'Verification Test ' + TestDataGen.getCurrentTimestamp()
    * def requestBody =
      """
      {
        "name": "#(objectName)",
        "data": {
          "color": "blue",
          "capacity": "256 GB"
        }
      }
      """
    # Create object
    Given path '/objects'
    And request requestBody
    When method post
    Then status 200
    * def createdId = response.id

    # Verify by getting the object
    Given path '/objects', createdId
    When method get
    Then status 200
    And match response.id == createdId
    And match response.name == objectName

  @regression @update @put
  Scenario: PUT - Update entire object
    # First create an object
    * def initialName = 'Initial Object ' + TestDataGen.getCurrentTimestamp()
    * def createRequest =
      """
      {
        "name": "#(initialName)",
        "data": { "year": 2020 }
      }
      """
    Given path '/objects'
    And request createRequest
    When method post
    Then status 200
    * def objectId = response.id

    # Now update the entire object
    * def updatedName = 'Updated Object ' + TestDataGen.getCurrentTimestamp()
    * def updateRequest =
      """
      {
        "name": "#(updatedName)",
        "data": {
          "year": 2024,
          "price": 2999.99,
          "color": "Silver"
        }
      }
      """
    Given path '/objects', objectId
    And request updateRequest
    When method put
    Then status 200
    And match response.id == objectId
    And match response.name == updatedName
    And match response.data.year == 2024
    And match response.updatedAt == '#present'

  @regression @update @patch
  Scenario: PATCH - Partial update of object
    # First create an object
    * def objectName = 'Patch Test ' + TestDataGen.getCurrentTimestamp()
    * def createRequest =
      """
      {
        "name": "#(objectName)",
        "data": { "year": 2021, "color": "red" }
      }
      """
    Given path '/objects'
    And request createRequest
    When method post
    Then status 200
    * def objectId = response.id

    # Partial update - only update name
    * def patchRequest =
      """
      {
        "name": "Patched Name"
      }
      """
    Given path '/objects', objectId
    And request patchRequest
    When method patch
    Then status 200
    And match response.id == objectId
    And match response.name == 'Patched Name'

  @smoke @delete
  Scenario: DELETE - Delete an object
    # First create an object
    * def objectName = 'To Be Deleted ' + TestDataGen.getCurrentTimestamp()
    * def createRequest =
      """
      {
        "name": "#(objectName)",
        "data": { "temp": true }
      }
      """
    Given path '/objects'
    And request createRequest
    When method post
    Then status 200
    * def objectId = response.id
    * print 'Created object to delete, ID:', objectId

    # Now delete the object
    Given path '/objects', objectId
    When method delete
    Then status 200
    And match response.message == '#present'
    * print 'Delete response:', response

  @regression @complete-flow
  Scenario: Complete CRUD Flow - Create, Read, Update, Delete
    # 1. CREATE
    * def objectName = 'CRUD Flow Test ' + TestDataGen.getCurrentTimestamp()
    * def createRequest =
      """
      {
        "name": "#(objectName)",
        "data": {
          "year": 2023,
          "price": 1499.99
        }
      }
      """
    Given path '/objects'
    And request createRequest
    When method post
    Then status 200
    * def objectId = response.id
    * print 'Step 1 - Created object ID:', objectId

    # 2. READ
    Given path '/objects', objectId
    When method get
    Then status 200
    And match response.id == objectId
    And match response.name == objectName
    * print 'Step 2 - Read object successfully'

    # 3. UPDATE
    * def updateRequest =
      """
      {
        "name": "#(objectName) - Updated",
        "data": {
          "year": 2024,
          "price": 1699.99
        }
      }
      """
    Given path '/objects', objectId
    And request updateRequest
    When method put
    Then status 200
    And match response.name contains 'Updated'
    * print 'Step 3 - Updated object successfully'

    # 4. DELETE
    Given path '/objects', objectId
    When method delete
    Then status 200
    * print 'Step 4 - Deleted object successfully'

  @regression @get @pagination
  Scenario: GET - Retrieve objects with query parameters
    Given path '/objects'
    And param id = '3'
    When method get
    Then status 200
    * print 'Filtered response:', response

  @regression @negative
  Scenario: POST - Create object with missing required fields
    * def invalidRequest = {}
    Given path '/objects'
    And request invalidRequest
    When method post
    Then status 400
    * print 'Error response:', response

  @regression @negative
  Scenario: PUT - Update non-existent object
    * def updateRequest =
      """
      {
        "name": "Non-existent",
        "data": { "test": true }
      }
      """
    Given path '/objects', 'invalid-id-999999'
    And request updateRequest
    When method put
    Then status 404
    * print 'Error response:', response

  @regression @negative
  Scenario: DELETE - Delete non-existent object
    Given path '/objects', 'invalid-id-999999'
    When method delete
    Then status 404
    * print 'Error response:', response
