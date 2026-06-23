pipeline {
    agent any

    environment {
        IMAGE_NAME = "hotel-backend"
        IMAGE_TAG = "${env.BUILD_NUMBER}"
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Install Dependencies') {
            steps {
                dir('backend') {
                    sh 'npm install'
                }
            }
        }

        stage('Lint / Test') {
            steps {
                dir('backend') {
                    // Replace with real tests, e.g. `npm test`
                    sh 'echo "No tests configured yet"'
                }
            }
        }

        stage('Build Docker Image') {
            steps {
                dir('backend') {
                    sh "docker build -t ${IMAGE_NAME}:${IMAGE_TAG} ."
                }
            }
        }

        stage('Run Container (smoke test)') {
            steps {
                sh "docker run -d --name ${IMAGE_NAME}-test -p 3001:3000 ${IMAGE_NAME}:${IMAGE_TAG}"
                sh "sleep 5 && curl -f http://localhost:3001/health"
            }
            post {
                always {
                    sh "docker rm -f ${IMAGE_NAME}-test || true"
                }
            }
        }

        stage('Push Image') {
            when {
                branch 'main'
            }
            steps {
                // Replace with real registry credentials/push, e.g.:
                // sh "docker tag ${IMAGE_NAME}:${IMAGE_TAG} <registry>/${IMAGE_NAME}:${IMAGE_TAG}"
                // sh "docker push <registry>/${IMAGE_NAME}:${IMAGE_TAG}"
                echo "Push step placeholder - configure registry credentials"
            }
        }
    }

    post {
        always {
            echo "Pipeline finished: ${currentBuild.currentResult}"
        }
    }
}
