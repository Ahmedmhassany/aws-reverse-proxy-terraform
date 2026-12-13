pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    environment {
        AWS_DEFAULT_REGION = 'eu-north-1'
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

        stage('AWS Authentication') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'aws-terraform-credentials',
                    usernameVariable: 'AWS_ACCESS_KEY_ID',
                    passwordVariable: 'AWS_SECRET_ACCESS_KEY'
                )]) {
                    sh 'aws sts get-caller-identity'
                }
            }
        }

        stage('Terraform Init') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'aws-terraform-credentials',
                        usernameVariable: 'AWS_ACCESS_KEY_ID',
                        passwordVariable: 'AWS_SECRET_ACCESS_KEY'
                    ),
                    string(credentialsId: 'tf-state-bucket', variable: 'TF_STATE_BUCKET')
                ]) {
                    // Single quotes: the shell expands the secret, so Groovy never interpolates it.
                    sh 'terraform init -input=false -backend-config="bucket=$TF_STATE_BUCKET"'
                }
            }
        }

        stage('Terraform Validate') {
            steps {
                sh 'terraform validate'
            }
        }

        stage('Terraform Plan') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'aws-terraform-credentials',
                        usernameVariable: 'AWS_ACCESS_KEY_ID',
                        passwordVariable: 'AWS_SECRET_ACCESS_KEY'
                    ),
                    string(credentialsId: 'admin-ssh-cidr', variable: 'TF_VAR_admin_ssh_cidr')
                ]) {
                    script {
                        def planExitCode = sh(
                            script: 'terraform plan -input=false -no-color -detailed-exitcode -out=terraform.tfplan',
                            returnStatus: true
                        )

                        if (planExitCode == 1) {
                            error('Terraform plan failed. Check the console output.')
                        }

                        env.TF_PLAN_EXIT_CODE = planExitCode.toString()

                        if (planExitCode == 0) {
                            echo 'No infrastructure changes detected.'
                        } else {
                            echo 'Infrastructure changes detected. Manual approval is required.'
                        }
                    }
                }
            }
        }

        stage('Manual Approval') {
            when {
                expression {
                    env.TF_PLAN_EXIT_CODE == '2'
                }
            }
            steps {
                input(
                    message: 'Review the Terraform Plan in the Console Output. Do you approve applying these changes to AWS?',
                    ok: 'Approve Terraform Apply'
                )
            }
        }

        stage('Terraform Apply') {
            when {
                expression {
                    env.TF_PLAN_EXIT_CODE == '2'
                }
            }
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'aws-terraform-credentials',
                    usernameVariable: 'AWS_ACCESS_KEY_ID',
                    passwordVariable: 'AWS_SECRET_ACCESS_KEY'
                )]) {
                    sh 'terraform apply -input=false -no-color terraform.tfplan'
                }
            }
        }
    }

    post {
        always {
            sh 'rm -f terraform.tfplan'
        }

        success {
            echo 'Terraform pipeline completed successfully.'
        }

        failure {
            echo 'Terraform pipeline failed. Check the console output.'
        }
    }
}
