pipeline {
    agent { label 'backend' }  
    
    

    stages {

        stage('Give permission') {
            steps {
                script {
                    
                    sh 'chmod +x ./mvnw'
                }
            }
        } 

        stage('Lint') {
            steps {
                script {
                    
                    sh './mvnw pmd:pmd'
                }
            }
        }            

        stage('Build') {
            steps {
                script {
                    
                    sh './mvnw clean package'  
                }
            }
        }   

        stage('Create GitHub Release') {
            when {
                branch 'main'
            }
            steps {
                script {
                     
                        def artifactId = sh(script: "./mvnw help:evaluate -Dexpression=project.artifactId -q -DforceStdout", returnStdout: true).trim()
                        def version = sh(script: "./mvnw help:evaluate -Dexpression=project.version -q -DforceStdout", returnStdout: true).trim()
                                        

                        sh 'git remote set-url origin git@github.com:NazarPry/MyBackendInter.git'

                        
                        sh """
                            git tag v${version}
                            git push origin v${version}
                        """                     
                        
                        sh """
                            gh release create v${version} target/${artifactId}-${version}.jar --title "Release v${version}" --notes "Automatically generated release"
                        """
                     
                }  
            } 
        }

        
    }
    
    post {
                
        always {
            cleanWs()      
        }
    }
}