@ignore
Feature: Common API Helpers
  Reusable helper scenarios for API testing

  Scenario: Set Common Headers
    * def commonHeaders =
      """
      {
        "Content-Type": "application/json",
        "Accept": "application/json",
        "X-Request-ID": "#(java.util.UUID.randomUUID().toString())",
        "X-Correlation-ID": "#(java.util.UUID.randomUUID().toString())"
      }
      """
    * configure headers = commonHeaders

  Scenario: Wait for Status
    * def sleep =
      """
      function(millis) {
        java.lang.Thread.sleep(millis);
      }
      """

  Scenario: Retry Logic
    * def maxRetries = 3
    * def retryCount = 0
    * def retryInterval = 2000

  Scenario: Validate Response Time
    * def maxResponseTime = 3000
    * assert responseTime < maxResponseTime

  Scenario: Generate Random Test Data
    * def randomEmail = 'test_' + java.lang.System.currentTimeMillis() + '@example.com'
    * def randomString = function(length){ return java.util.UUID.randomUUID().toString().substring(0, length) }
    * def randomNumber = function(min, max){ return Math.floor(Math.random() * (max - min + 1)) + min }
    * def currentTimestamp = java.lang.System.currentTimeMillis()
