@ignore
Feature: Database Operations Helper
  Reusable database operation scenarios

  Scenario: Execute SELECT Query
    * def DbUtils = Java.type('com.enterprise.utils.DatabaseUtils')
    * def dbUrl = dbConfig.url
    * def dbUser = dbConfig.username
    * def dbPassword = dbConfig.password
    * def query = 'SELECT * FROM users WHERE email = "test@example.com"'
    * def result = DbUtils.executeQuery(dbUrl, dbUser, dbPassword, query)

  Scenario: Execute INSERT Query
    * def DbUtils = Java.type('com.enterprise.utils.DatabaseUtils')
    * def dbUrl = dbConfig.url
    * def dbUser = dbConfig.username
    * def dbPassword = dbConfig.password
    * def query = 'INSERT INTO users (name, email) VALUES ("Test User", "test@example.com")'
    * def rowsAffected = DbUtils.executeUpdate(dbUrl, dbUser, dbPassword, query)

  Scenario: Clean Up Test Data
    * def DbUtils = Java.type('com.enterprise.utils.DatabaseUtils')
    * def dbUrl = dbConfig.url
    * def dbUser = dbConfig.username
    * def dbPassword = dbConfig.password
    * def query = 'DELETE FROM users WHERE email LIKE "test_%@example.com"'
    * def rowsAffected = DbUtils.executeUpdate(dbUrl, dbUser, dbPassword, query)
