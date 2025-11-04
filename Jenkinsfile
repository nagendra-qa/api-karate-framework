pipeline {
    agent any

    parameters {
        choice(name: 'ENVIRONMENT', choices: ['dev', 'qa', 'staging', 'prod'], description: 'Select environment')
        choice(name: 'TEST_SUITE', choices: ['smoke', 'regression', 'sanity', 'all'], description: 'Select test suite')
        string(name: 'THREAD_COUNT', defaultValue: '5', description: 'Number of parallel threads')
    }

    environment {
        MAVEN_HOME = tool 'Maven'
        JAVA_HOME = tool 'JDK17'
        PATH = "${MAVEN_HOME}/bin:${JAVA_HOME}/bin:${env.PATH}"
    }

    stages {
        stage('Checkout') {
            steps {
                script {
                    echo "Checking out code from repository..."
                    checkout scm
                }
            }
        }

        stage('Clean') {
            steps {
                script {
                    echo "Cleaning previous build artifacts..."
                    sh 'mvn clean'
                }
            }
        }

        stage('Run Tests') {
            steps {
                script {
                    echo "Running ${params.TEST_SUITE} tests on ${params.ENVIRONMENT} environment..."

                    def testCommand = "mvn test -Dkarate.env=${params.ENVIRONMENT}"

                    if (params.TEST_SUITE != 'all') {
                        testCommand += " -P${params.TEST_SUITE}"
                    }

                    sh testCommand
                }
            }
        }

        stage('Generate Reports') {
            steps {
                script {
                    echo "Generating test reports..."
                    // Publish HTML reports
                    publishHTML([
                        allowMissing: false,
                        alwaysLinkToLastBuild: true,
                        keepAll: true,
                        reportDir: 'target/karate-reports',
                        reportFiles: 'karate-summary.html',
                        reportName: 'Karate Test Report'
                    ])

                    // Publish JUnit test results
                    junit 'target/surefire-reports/*.xml'
                }
            }
        }

        stage('Archive Artifacts') {
            steps {
                script {
                    echo "Archiving test artifacts..."
                    archiveArtifacts artifacts: 'target/karate-reports/**/*', allowEmptyArchive: true
                    archiveArtifacts artifacts: 'target/logs/**/*', allowEmptyArchive: true
                }
            }
        }
    }

    post {
        always {
            echo "Test execution completed!"
            cleanWs()
        }
        success {
            echo "All tests passed successfully!"
            // Add email notification or Slack notification here
        }
        failure {
            echo "Some tests failed. Please check the reports."
            // Add email notification or Slack notification here
        }
    }
}
