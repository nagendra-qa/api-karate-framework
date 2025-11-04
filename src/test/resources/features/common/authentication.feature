@ignore
Feature: Authentication Helper
  Reusable authentication scenarios

  Background:
    * url authUrl

  Scenario: Get OAuth Token
    Given path '/oauth/token'
    And header Content-Type = 'application/json'
    And request
      """
      {
        "grant_type": "password",
        "username": "#(username)",
        "password": "#(password)",
        "client_id": "test_client"
      }
      """
    When method post
    Then status 200
    * def accessToken = response.access_token
    * def tokenType = response.token_type

  Scenario: Get Basic Auth Header
    * def credentials = username + ':' + password
    * def encodedCredentials = java.util.Base64.getEncoder().encodeToString(credentials.getBytes())
    * def basicAuthHeader = 'Basic ' + encodedCredentials

  Scenario: Get Bearer Token Header
    * call read('classpath:features/common/authentication.feature@Get OAuth Token')
    * def authorizationHeader = tokenType + ' ' + accessToken
