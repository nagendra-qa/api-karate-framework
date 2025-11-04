@smoke @regression
Feature: Restful API Dev - Get Objects
  Test GET calls to restful-api.dev objects endpoint

  Background:
    * url 'https://api.restful-api.dev'
    * header Accept = 'application/json'
    * header Content-Type = 'application/json'

  @smoke @get
  Scenario: Get all objects successfully
    Given path '/objects'
    When method get
    Then status 200
    And match response == '#array'
    And match response[0].id == '#present'
    And match response[0].name == '#present'
    And match responseTime < 5000
    * print 'Response:', response
    * print 'Total objects returned:', response.length

  @regression @get
  Scenario: Get all objects and validate response structure
    Given path '/objects'
    When method get
    Then status 200
    And match response == '#array'
    And match response[0] contains { id: '#notnull', name: '#string' }
    And match each response contains { id: '#string', name: '#string' }
    * print 'First object ID:', response[0].id
    * print 'First object name:', response[0].name

  @regression @get
  Scenario: Get specific object by ID
    # First get all objects to get a valid ID
    Given path '/objects'
    When method get
    Then status 200
    * def firstObjectId = response[0].id
    * print 'Using object ID:', firstObjectId

    # Now get specific object by ID
    Given path '/objects', firstObjectId
    When method get
    Then status 200
    And match response.id == firstObjectId
    And match response.name == '#string'
    And match responseTime < 5000
    * print 'Object details:', response

  @regression @get
  Scenario: Get objects and extract specific fields
    Given path '/objects'
    When method get
    Then status 200
    And match response == '#array'

    # Extract all IDs
    * def allIds = karate.jsonPath(response, '$[*].id')
    * print 'All IDs:', allIds

    # Extract all names
    * def allNames = karate.jsonPath(response, '$[*].name')
    * print 'All names:', allNames

  @regression @get @negative
  Scenario: Get non-existent object
    Given path '/objects', 'invalid-id-99999'
    When method get
    Then status 404
    And match response.error == '#present'
    * print 'Error response:', response

  @regression @get
  Scenario: Get objects with response time validation
    Given path '/objects'
    When method get
    Then status 200
    And assert responseTime < 3000
    * print 'API response time:', responseTime, 'ms'

  @regression @get
  Scenario: Get objects and validate data types
    Given path '/objects'
    When method get
    Then status 200
    And match response == '#array'
    And match response[0].id == '#string'
    And match response[0].name == '#string'
    # If data field exists, validate it
    * def hasData = response[0].data != null
    * if (hasData) karate.match(response[0].data, '#object')
