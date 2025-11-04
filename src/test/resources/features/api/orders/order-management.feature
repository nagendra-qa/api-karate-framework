@smoke @regression
Feature: Order Management API
  As an API consumer
  I want to manage orders
  So that I can process customer orders

  Background:
    * url baseUrl
    * path '/orders'
    * call read('classpath:features/common/helpers.feature@Set Common Headers')
    * def TestDataGen = Java.type('com.enterprise.utils.TestDataGenerator')

  @smoke @create
  Scenario: Create a new order successfully
    * def orderPayload = read('classpath:data/payloads/order-create.json')
    * set orderPayload.customerId = TestDataGen.generateUUID()
    * set orderPayload.orderNumber = 'ORD-' + TestDataGen.getCurrentTimestamp()
    * request orderPayload
    When method post
    Then status 201
    And match response.id == '#present'
    And match response.orderNumber == orderPayload.orderNumber
    And match response.status == 'PENDING'
    And match response.totalAmount == '#number'
    * def orderId = response.id

  @regression @update
  Scenario: Update order status
    # Create order
    * def orderPayload = read('classpath:data/payloads/order-create.json')
    * set orderPayload.orderNumber = 'ORD-' + TestDataGen.getCurrentTimestamp()
    * request orderPayload
    When method post
    Then status 201
    * def orderId = response.id

    # Update status to PROCESSING
    * def statusUpdate = { status: 'PROCESSING' }
    Given path orderId, 'status'
    And request statusUpdate
    When method patch
    Then status 200
    And match response.status == 'PROCESSING'

  @regression @read
  Scenario: Get order by ID with details
    # Create order
    * def orderPayload = read('classpath:data/payloads/order-create.json')
    * set orderPayload.orderNumber = 'ORD-' + TestDataGen.getCurrentTimestamp()
    * request orderPayload
    When method post
    Then status 201
    * def orderId = response.id

    # Get order
    Given path orderId
    When method get
    Then status 200
    And match response.id == orderId
    And match response.items == '#array'
    And match response.totalAmount == '#number'

  @regression @cancel
  Scenario: Cancel order
    # Create order
    * def orderPayload = read('classpath:data/payloads/order-create.json')
    * set orderPayload.orderNumber = 'ORD-' + TestDataGen.getCurrentTimestamp()
    * request orderPayload
    When method post
    Then status 201
    * def orderId = response.id

    # Cancel order
    Given path orderId, 'cancel'
    When method post
    Then status 200
    And match response.status == 'CANCELLED'

  @regression @search
  Scenario: Search orders by customer ID
    Given param customerId = 'CUST-123'
    And param page = 1
    And param limit = 10
    When method get
    Then status 200
    And match response.data == '#array'

  @regression @negative
  Scenario: Create order with invalid items
    * def orderPayload = { items: [] }
    * request orderPayload
    When method post
    Then status 400
    And match response.error == '#present'
