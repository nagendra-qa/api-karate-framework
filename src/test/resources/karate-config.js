function fn() {
    // Get environment from system property or default to 'qa'
    var env = karate.env || 'qa';
    karate.log('========================================');
    karate.log('Environment selected:', env);
    karate.log('========================================');

    // Base configuration object
    var config = {
        env: env,
        baseUrl: '',
        authUrl: '',
        username: '',
        password: '',
        apiKey: '',
        timeout: 30000,
        retryCount: 3,
        certFile: '',
        certPassword: ''
    };

    // ----- Environment-specific Configuration -----
    if (env === 'dev') {
        config.baseUrl = 'https://dev-api.example.com/api/v1';
        config.authUrl = 'https://dev-auth.example.com/oauth/token';
        config.username = 'dev_user';
        config.password = 'dev_password';
        config.apiKey = 'dev_api_key_12345';
    }
    else if (env === 'qa') {
        config.baseUrl = 'https://qa-api.example.com/api/v1';
        config.authUrl = 'https://qa-auth.example.com/oauth/token';
        config.username = 'qa_user';
        config.password = 'qa_password';
        config.apiKey = 'qa_api_key_12345';
    }
    else if (env === 'staging') {
        config.baseUrl = 'https://staging-api.example.com/api/v1';
        config.authUrl = 'https://staging-auth.example.com/oauth/token';
        config.username = 'staging_user';
        config.password = 'staging_password';
        config.apiKey = 'staging_api_key_12345';
    }
    else if (env === 'prod') {
        config.baseUrl = 'https://api.example.com/api/v1';
        config.authUrl = 'https://auth.example.com/oauth/token';
        config.username = 'prod_user';
        config.password = 'prod_password';
        config.apiKey = 'prod_api_key_12345';
    }

    // ----- Global Configuration -----
    // SSL Configuration
    if (config.certFile) {
        karate.configure('ssl', {
            keyStore: config.certFile,
            keyStorePassword: config.certPassword,
            trustAll: true
        });
    } else {
        karate.configure('ssl', true); // Trust all certificates (for dev/qa only)
    }

    // Timeout Configuration
    karate.configure('connectTimeout', config.timeout);
    karate.configure('readTimeout', config.timeout * 2);

    // Retry Configuration
    karate.configure('retry', { count: config.retryCount, interval: 2000 });

    // Log Pretty Print
    karate.configure('logPrettyRequest', true);
    karate.configure('logPrettyResponse', true);

    // Report Configuration
    karate.configure('report', { showLog: true, showAllSteps: false });

    // ----- Custom Functions -----
    // Function to generate random email
    config.generateRandomEmail = function() {
        var timestamp = new Date().getTime();
        return 'test_' + timestamp + '@example.com';
    };

    // Function to generate random string
    config.generateRandomString = function(length) {
        var result = '';
        var characters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
        for (var i = 0; i < length; i++) {
            result += characters.charAt(Math.floor(Math.random() * characters.length));
        }
        return result;
    };

    // Function to generate random number
    config.generateRandomNumber = function(min, max) {
        return Math.floor(Math.random() * (max - min + 1)) + min;
    };

    // Function to get current timestamp
    config.getCurrentTimestamp = function() {
        return new Date().getTime();
    };

    // Function to get formatted date
    config.getFormattedDate = function(format) {
        var date = new Date();
        if (format === 'YYYY-MM-DD') {
            return date.getFullYear() + '-' +
                   ('0' + (date.getMonth() + 1)).slice(-2) + '-' +
                   ('0' + date.getDate()).slice(-2);
        }
        return date.toISOString();
    };

    // Function to wait/sleep
    config.sleep = function(milliseconds) {
        java.lang.Thread.sleep(milliseconds);
    };

    // ----- Read External Files -----
    // Read common headers
    config.commonHeaders = karate.read('classpath:data/headers/common-headers.json');

    // ----- Database Configuration (if needed) -----
    config.dbConfig = {
        url: 'jdbc:h2:mem:testdb',
        username: 'sa',
        password: '',
        driverClassName: 'org.h2.Driver'
    };

    // Log final configuration (without sensitive data)
    karate.log('Base URL:', config.baseUrl);
    karate.log('Auth URL:', config.authUrl);
    karate.log('Environment setup completed successfully!');

    return config;
}
