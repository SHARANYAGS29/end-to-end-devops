pipeline {
    agent any

    environment {
        AWS_REGION   = 'ap-south-1'
        PROJECT_NAME = 'devops-demo-app'
    }

    stages {
        stage('1. Checkout Code') {
            steps {
                checkout scm
            }
        }

        stage('2. Provision Infrastructure (Terraform)') {
            steps {
                withCredentials([
                    usernamePassword(credentialsId: 'aws-user-pass', usernameVariable: 'AWS_ACCESS_KEY_ID', passwordVariable: 'AWS_SECRET_ACCESS_KEY'),
                    string(credentialsId: 'rds-db-password', variable: 'TF_VAR_db_password')
                ]) {
                    dir('terraform') {
                        bat 'terraform init'
                        bat 'terraform apply -auto-approve'
                    }
                }
            }
        }

        stage('3. Build & Push Docker Image') {
            steps {
                withCredentials([
                    usernamePassword(credentialsId: 'aws-user-pass', usernameVariable: 'AWS_ACCESS_KEY_ID', passwordVariable: 'AWS_SECRET_ACCESS_KEY')
                ]) {
                    bat '''
                        for /f "tokens=*" %%i in ('aws sts get-caller-identity --query Account --output text') do set AWS_ACCOUNT_ID=%%i
                        set ECR_REPO=%AWS_ACCOUNT_ID%.dkr.ecr.%AWS_REGION%.amazonaws.com/%PROJECT_NAME%
                        aws ecr get-login-password --region %AWS_REGION% | docker login --username AWS --password-stdin %ECR_REPO%
                        docker build -t %PROJECT_NAME%:%BUILD_NUMBER% .
                        docker tag %PROJECT_NAME%:%BUILD_NUMBER% %ECR_REPO%:%BUILD_NUMBER%
                        docker tag %PROJECT_NAME%:%BUILD_NUMBER% %ECR_REPO%:latest
                        docker push %ECR_REPO%:%BUILD_NUMBER%
                        docker push %ECR_REPO%:latest
                    '''
                }
            }
        }

        stage('4. Deploy to AWS ECS') {
            steps {
                withCredentials([
                    usernamePassword(credentialsId: 'aws-user-pass', usernameVariable: 'AWS_ACCESS_KEY_ID', passwordVariable: 'AWS_SECRET_ACCESS_KEY')
                ]) {
                    bat '''
                        aws ecs update-service --cluster %PROJECT_NAME%-cluster --service %PROJECT_NAME%-service --force-new-deployment --region %AWS_REGION%
                    '''
                }
            }
        }
    }

    post {
        always {
            bat 'docker rmi %PROJECT_NAME%:%BUILD_NUMBER% || exit 0'
        }
    }
}