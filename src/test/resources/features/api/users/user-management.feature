@smoke @regression
Feature: User Management API - CRUD Operations
  As an API consumer
  I want to perform CRUD operations on users
  So that I can manage user data effectively

  Background:
    * url baseUrl
    * path '/users'
    * call read('classpath:features/common/helpers.feature@Set Common Headers')
    * def TestDataGen = Java.type('com.enterprise.utils.TestDataGenerator')
    * def randomEmail = TestDataGen.generateEmail()
    * def randomName = TestDataGen.generateFullName()

  @debug
  Scenario: create a new user with debug enabled
    # Enable detailed logging
    * configure logPrettyRequest = true
    * configure logPrettyResponse = true

    # Load test data
    * def testdata = read('classpath:data/payloads/user-create.json')
    * print '========== DEBUG: Original Payload =========='
    * print karate.pretty(testdata)

    # Set dynamic email
    * set testdata.email = randomEmail
    * set testdata.name = randomName

    * print '========== DEBUG: Modified Payload =========='
    * print karate.pretty(testdata)
    * print 'Email:', testdata.email
    * print 'Name:', testdata.name

    # Send request
    * request testdata
    * print '========== DEBUG: Sending Request =========='
    * print 'URL:', baseUrl + '/users'

    When method post

    # Debug response
    * print '========== DEBUG: Response Received =========='
    * print 'Status Code:', responseStatus
    * print 'Response Time:', responseTime, 'ms'
    * print 'Response Body:', karate.pretty(response)
    * print 'Response Headers:', responseHeaders

    Then status 201
    And match response.id == '#present'
    And match response.email == testdata.email

    * def userId = response.id
    * print '========== DEBUG: Test Complete =========='
    * print 'Created User ID:', userId


  @smoke @create
  Scenario: Create a new user successfully
    * def userPayload = read('classpath:data/payloads/user-create.json')
    * set userPayload.email = randomEmail
    * set userPayload.name = randomName
    * request userPayload
    When method post
    Then status 201
    And match response.id == '#present'
    And match response.email == userPayload.email
    And match response.name == userPayload.name
    And match response.createdAt == '#present'
    And match responseTime < 3000
    * def userId = response.id
    * print 'Created User ID:', userId

  @regression @create @negative
  Scenario: Create user with duplicate email - should fail
    * def userPayload = read('classpath:data/payloads/user-create.json')
    * set userPayload.email = 'duplicate@example.com'
    * request userPayload
    When method post
    Then status 201
    # Try to create again with same email
    * request userPayload
    When method post
    Then status 409
    And match response.error == '#present'
    And match response.message contains 'already exists'

  @regression @create @negative
  Scenario: Create user with invalid email format
    * def userPayload = read('classpath:data/payloads/user-create.json')
    * set userPayload.email = 'invalid-email'
    * request userPayload
    When method post
    Then status 400
    And match response.error == '#present'
    And match response.message contains 'invalid'

  @regression @create @negative
  Scenario: Create user with missing required fields
    * request { email: '#(randomEmail)' }
    When method post
    Then status 400
    And match response.error == '#present'

  @smoke @read
  Scenario: Get user by ID successfully
    # First create a user
    * def userPayload = read('classpath:data/payloads/user-create.json')
    * set userPayload.email = randomEmail
    * set userPayload.name = randomName
    * request userPayload
    When method post
    Then status 201
    * def userId = response.id

    # Now get the user
    Given path userId
    When method get
    Then status 200
    And match response.id == userId
    And match response.email == userPayload.email
    And match response.name == userPayload.name
    And match responseTime < 2000

  @regression @read
  Scenario: Get all users with pagination
    Given param page = 1
    And param limit = 10
    When method get
    Then status 200
    And match response.data == '#array'
    And match response.page == 1
    And match response.limit == 10
    And match response.total == '#number'
    And match each response.data contains { id: '#string', email: '#string', name: '#string' }

  @regression @read @negative
  Scenario: Get user with non-existent ID
    Given path 'non-existent-id-12345'
    When method get
    Then status 404
    And match response.error == '#present'
    And match response.message contains 'not found'

  @regression @update
  Scenario: Update user successfully
    # First create a user
    * def userPayload = read('classpath:data/payloads/user-create.json')
    * set userPayload.email = randomEmail
    * set userPayload.name = randomName
    * request userPayload
    When method post
    Then status 201
    * def userId = response.id

    # Now update the user
    * def updatePayload = { name: 'Updated Name', phone: '1234567890' }
    Given path userId
    And request updatePayload
    When method put
    Then status 200
    And match response.id == userId
    And match response.name == 'Updated Name'
    And match response.phone == '1234567890'
    And match response.updatedAt == '#present'

  @regression @update
  Scenario: Partial update user (PATCH)
    # First create a user
    * def userPayload = read('classpath:data/payloads/user-create.json')
    * set userPayload.email = randomEmail
    * request userPayload
    When method post
    Then status 201
    * def userId = response.id

    # Now partially update
    * def patchPayload = { phone: '9876543210' }
    Given path userId
    And request patchPayload
    When method patch
    Then status 200
    And match response.id == userId
    And match response.phone == '9876543210'
    And match response.email == userPayload.email

  @regression @update @negative
  Scenario: Update non-existent user
    * def updatePayload = { name: 'Test' }
    Given path 'non-existent-id-12345'
    And request updatePayload
    When method put
    Then status 404

  @smoke @delete
  Scenario: Delete user successfully
    # First create a user
    * def userPayload = read('classpath:data/payloads/user-create.json')
    * set userPayload.email = randomEmail
    * request userPayload
    When method post
    Then status 201
    * def userId = response.id

    # Now delete the user
    Given path userId
    When method delete
    Then status 204

    # Verify user is deleted
    Given path userId
    When method get
    Then status 404

  @regression @delete @negative
  Scenario: Delete non-existent user
    Given path 'non-existent-id-12345'
    When method delete
    Then status 404

  @regression @search
  Scenario: Search users by email
    Given param email = 'test@example.com'
    When method get
    Then status 200
    And match response.data == '#array'
    And match each response.data[*].email contains 'test@example.com'

  @regression @search
  Scenario: Search users by name
    Given param name = 'John'
    When method get
    Then status 200
    And match response.data == '#array'


