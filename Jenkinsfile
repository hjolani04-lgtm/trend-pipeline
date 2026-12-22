pipeline {
    agent { label 'maven' }
    environment {
        JAVA_HOME = '/usr/lib/jvm/java-8-openjdk-amd64'
    }
    stages {
        stage('Build') {
            steps {
                sh 'mvn -B clean deploy -DskipTests'
            }
        }
        stage('Test') {
            steps {
                sh 'mvn -B test'
            }
            post {
                always {
                    junit 'target/surefire-reports/*.xml'
                }
            }
        }
        stage('SonarCloud') {
            environment {
                JAVA_HOME = '/usr/lib/jvm/java-21-openjdk-amd64'
                SCANNER_HOME = tool 'sonar-scanner'
            }
            steps {
                withSonarQubeEnv('sonarcloud') {
                    sh '$SCANNER_HOME/bin/sonar-scanner -Dsonar.qualitygate.wait=true'
                }
            }
        }
    }
}
