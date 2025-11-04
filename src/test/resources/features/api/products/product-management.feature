@smoke @regression
Feature: Product Management API - CRUD Operations
  As an API consumer
  I want to perform CRUD operations on products
  So that I can manage product catalog

  Background:
    * url baseUrl
    * path '/products'
    * call read('classpath:features/common/helpers.feature@Set Common Headers')
    * def TestDataGen = Java.type('com.enterprise.utils.TestDataGenerator')
    * def randomProductName = TestDataGen.generateCompanyName() + ' Product'
    * def randomPrice = TestDataGen.generatePrice(10.0, 1000.0)

  @smoke @create
  Scenario: Create a new product successfully
    * def productPayload = read('classpath:data/payloads/product-create.json')
    * set productPayload.name = randomProductName
    * set productPayload.price = randomPrice
    * set productPayload.sku = 'SKU-' + TestDataGen.generateUUID()
    * request productPayload
    When method post
    Then status 201
    And match response.id == '#present'
    And match response.name == productPayload.name
    And match response.price == productPayload.price
    And match response.sku == productPayload.sku
    And match response.createdAt == '#present'
    * def productId = response.id

  @smoke @read
  Scenario: Get product by ID
    # First create a product
    * def productPayload = read('classpath:data/payloads/product-create.json')
    * set productPayload.name = randomProductName
    * set productPayload.sku = 'SKU-' + TestDataGen.generateUUID()
    * request productPayload
    When method post
    Then status 201
    * def productId = response.id

    # Get the product
    Given path productId
    When method get
    Then status 200
    And match response.id == productId
    And match response.name == productPayload.name
    And match response.price == '#number'

  @regression @read
  Scenario: Get all products with filters
    Given param category = 'electronics'
    And param minPrice = 100
    And param maxPrice = 500
    And param page = 1
    And param limit = 20
    When method get
    Then status 200
    And match response.data == '#array'
    And match each response.data[*].category == 'electronics'
    And match each response.data[*].price >= 100
    And match each response.data[*].price <= 500

  @regression @update
  Scenario: Update product price and inventory
    # Create product
    * def productPayload = read('classpath:data/payloads/product-create.json')
    * set productPayload.sku = 'SKU-' + TestDataGen.generateUUID()
    * request productPayload
    When method post
    Then status 201
    * def productId = response.id

    # Update product
    * def updatePayload = { price: 299.99, inventory: 50 }
    Given path productId
    And request updatePayload
    When method put
    Then status 200
    And match response.price == 299.99
    And match response.inventory == 50

  @regression @delete
  Scenario: Delete product
    # Create product
    * def productPayload = read('classpath:data/payloads/product-create.json')
    * set productPayload.sku = 'SKU-' + TestDataGen.generateUUID()
    * request productPayload
    When method post
    Then status 201
    * def productId = response.id

    # Delete product
    Given path productId
    When method delete
    Then status 204

  @regression @negative
  Scenario: Create product with duplicate SKU
    * def sku = 'SKU-DUPLICATE-001'
    * def productPayload = read('classpath:data/payloads/product-create.json')
    * set productPayload.sku = sku
    * request productPayload
    When method post
    Then status 201

    # Try to create with same SKU
    * request productPayload
    When method post
    Then status 409

  @regression @negative
  Scenario: Create product with invalid price
    * def productPayload = read('classpath:data/payloads/product-create.json')
    * set productPayload.price = -10
    * request productPayload
    When method post
    Then status 400
    And match response.error == '#present'
