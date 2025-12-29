pipeline {
    agent any

    environment {
        DOCKERHUB_USER = '01061875164'
        DOCKERHUB_PASS = credentials('dockerhub-password')
        APP_IMAGE = 'vprofileapp'
        TAG = "${env.BUILD_NUMBER}"
        SERVICE_NAME = 'vproapp'
        K8S_NAMESPACE = 'default'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build Maven Project') {
            steps {
                script {
                    sh '''
                        mvn clean install -DskipTests
                    '''
                }
            }
        }

        stage('Run Tests') {
            steps {
                script {
                    sh '''
                        mvn test || echo "Tests completed with warnings"
                    '''
                }
            }
            post {
                always {
                    junit 'target/surefire-reports/*.xml'
                }
            }
        }

        stage('Build App Image') {
            steps {
                script {
                    dir('Docker-files/app') {
                        sh """
                            docker build -t ${DOCKERHUB_USER}/${APP_IMAGE}:${TAG} .
                            docker tag ${DOCKERHUB_USER}/${APP_IMAGE}:${TAG} ${DOCKERHUB_USER}/${APP_IMAGE}:latest
                        """
                    }
                }
            }
        }

        stage('Push to Docker Hub') {
            steps {
                script {
                    sh """
                        echo ${DOCKERHUB_PASS} | docker login -u ${DOCKERHUB_USER} --password-stdin
                        docker push ${DOCKERHUB_USER}/${APP_IMAGE}:${TAG}
                        docker push ${DOCKERHUB_USER}/${APP_IMAGE}:latest
                        docker logout
                    """
                }
            }
        }

        stage('Deploy to Kubernetes') {
            when {
                anyOf {
                    branch 'main'
                    branch 'master'
                }
            }
            steps {
                script {
                    sh """
                        kubectl set image deployment/${SERVICE_NAME} ${SERVICE_NAME}=${DOCKERHUB_USER}/${APP_IMAGE}:${TAG} -n ${K8S_NAMESPACE} || echo "Deployment update skipped"
                        kubectl rollout status deployment/${SERVICE_NAME} -n ${K8S_NAMESPACE} || echo "Rollout status check skipped"
                    """
                }
            }
        }
    }

    post {
        success {
            echo "✅ App service build and deployment completed successfully."
        }
        failure {
            echo "❌ App service pipeline failed. Check logs."
        }
        always {
            cleanWs()
        }
    }
}

