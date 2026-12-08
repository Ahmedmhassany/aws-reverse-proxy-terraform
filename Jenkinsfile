
pipeline {
    agent any

    options {
        timestamps()
    }

    stages {
        stage('Terraform Version') {
            steps {
                sh 'terraform --version'
            }
        }

        stage('AWS CLI Version') {
            steps {
                sh 'aws --version'
            }
        }

        stage('Terraform Init') {
            steps {
                sh 'terraform init -input=false'
            }
        }

        stage('Terraform Validate') {
            steps {
                sh 'terraform validate'
            }
        }
    }

    post {
        success {
            echo 'Terraform initialization and validation completed successfully.'
        }

        failure {
            echo 'Terraform pipeline failed. Check the console output.'
        }
    }
}
