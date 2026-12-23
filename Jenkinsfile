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
        stage('Publish Jar') {
            steps {
                sh '/snap/bin/aws s3 cp jarstaging/com/satish/demo-workshop/2.1.2/demo-workshop-2.1.2.jar s3://hjolani-trend-artifacts/builds/$BUILD_NUMBER/ --region eu-north-1'
            }
        }
                stage('Docker Image') {
            environment {
                REGISTRY = '174890129379.dkr.ecr.eu-north-1.amazonaws.com'
            }
            steps {
                sh '/snap/bin/aws ecr get-login-password --region eu-north-1 | docker login --username AWS --password-stdin $REGISTRY'
                sh 'docker build -t $REGISTRY/trend-pipeline:$BUILD_NUMBER .'
                sh 'docker push $REGISTRY/trend-pipeline:$BUILD_NUMBER'
            }
        }
                stage('Deploy') {
            steps {
                sh '/snap/bin/aws eks update-kubeconfig --region eu-north-1 --name trend-cluster'
                sh '/snap/bin/kubectl set image deployment/trend-app trend-app=174890129379.dkr.ecr.eu-north-1.amazonaws.com/trend-pipeline:$BUILD_NUMBER'
                sh '/snap/bin/kubectl rollout status deployment/trend-app --timeout=180s'
            }
        }
    }
}
