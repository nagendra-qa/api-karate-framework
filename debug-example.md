# Karate Debug Example

## Adding Print Statements to user-management.feature

```gherkin
@smoke @create
Scenario: Create a new user successfully - WITH DEBUG
  # Debug: Show initial payload
  * def userPayload = read('classpath:data/payloads/user-create.json')
  * print 'Original payload:', userPayload

  # Debug: Show random data
  * print 'Random email:', randomEmail
  * print 'Random name:', randomName

  * set userPayload.email = randomEmail
  * set userPayload.name = randomName

  # Debug: Show modified payload
  * print 'Modified payload:', userPayload

  * request userPayload

  # Debug: Show full request details
  * print 'Request URL:', baseUrl + '/users'
  * print 'Request body:', userPayload

  When method post

  # Debug: Show response
  * print 'Response status:', responseStatus
  * print 'Response body:', response
  * print 'Response time (ms):', responseTime
  * print 'Response headers:', responseHeaders

  Then status 201
  And match response.id == '#present'

  # Debug: Show extracted ID
  * def userId = response.id
  * print 'Created User ID:', userId
  * print 'User ID type:', karate.typeOf(userId)
```

## Output in Console:
```
Original payload: {name=John Doe, email=john.doe@example.com, phone=1234567890, ...}
Random email: test_1234@example.com
Random name: Sarah Johnson
Modified payload: {name=Sarah Johnson, email=test_1234@example.com, phone=1234567890, ...}
Request URL: https://api.example.com/users
Request body: {name=Sarah Johnson, email=test_1234@example.com, ...}
Response status: 201
Response body: {id=abc123, name=Sarah Johnson, email=test_1234@example.com, createdAt=2025-11-03T...}
Response time (ms): 234
Response headers: {Content-Type=[application/json], ...}
Created User ID: abc123
User ID type: string
```
