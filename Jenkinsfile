pipeline {
    agent any

    options {
        timestamps()
        timeout(time: 60, unit: 'MINUTES')
        disableConcurrentBuilds()
    }

    environment {
        DOCKER_IMAGE = 'topnuch/petstop'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build, Test and SonarQube Analysis') {
            steps {
                withSonarQubeEnv('SonarQube') {
                    sh '''
                        chmod +x mvnw

                        BRAVE_BINARY="${BRAVE_BINARY:-$(command -v brave-browser || true)}"

                        if [ -z "$BRAVE_BINARY" ] || [ ! -x "$BRAVE_BINARY" ]; then
                            echo "Brave browser is not installed or executable on this Jenkins agent."
                            echo "Install Brave or configure the BRAVE_BINARY environment variable."
                            exit 1
                        fi

                        echo "Using Brave browser: $BRAVE_BINARY"
                        "$BRAVE_BINARY" --version

                        ./mvnw -B clean verify sonar:sonar "-Dselenide.browserBinary=$BRAVE_BINARY"
                    '''
                }
            }
        }

        stage('OWASP Dependency-Check') {
            steps {
                sh '''
                    mkdir -p reports/dependency-check "$HOME/.dependency-check-data"

                    docker run --rm \
                        -u "$(id -u):$(id -g)" \
                        -v "$WORKSPACE:/src" \
                        -v "$WORKSPACE/reports/dependency-check:/report" \
                        -v "$HOME/.dependency-check-data:/usr/share/dependency-check/data" \
                        owasp/dependency-check:13.1.0 \
                        --project "Petstop" \
                        --scan /src \
                        --failOnCVSS 7.0 \
                        --format HTML \
                        --format JSON \
                        --out /report
                '''
            }
        }

        stage('Trivy Filesystem Scan') {
            steps {
                sh '''
                    mkdir -p "$HOME/.cache/trivy"

                    docker run --rm \
                        -v "$WORKSPACE:/work" \
                        -v "$HOME/.cache/trivy:/root/.cache/" \
                        aquasec/trivy:0.77.0 \
                        fs \
                        --exit-code 1 \
                        --severity HIGH,CRITICAL \
                        --no-progress \
                        /work
                '''
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build \
                        --pull \
                        -t "$DOCKER_IMAGE:$BUILD_NUMBER" \
                        -t "$DOCKER_IMAGE:latest" \
                        .
                '''
            }
        }

        stage('Trivy Image Scan') {
            steps {
                sh '''
                    docker run --rm \
                        -v /var/run/docker.sock:/var/run/docker.sock \
                        -v "$HOME/.cache/trivy:/root/.cache/" \
                        aquasec/trivy:0.77.0 \
                        image \
                        --exit-code 1 \
                        --severity HIGH,CRITICAL \
                        --no-progress \
                        "$DOCKER_IMAGE:$BUILD_NUMBER"
                '''
            }
        }

        stage('Push to Docker Hub') {
            when {
                branch 'main'
            }
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'petstop-dockerhub',
                        usernameVariable: 'DOCKERHUB_USERNAME',
                        passwordVariable: 'DOCKERHUB_PASSWORD'
                    )
                ]) {
                    sh '''
                        export DOCKER_CONFIG="$(mktemp -d)"
                        trap 'docker logout >/dev/null 2>&1 || true; rm -rf "$DOCKER_CONFIG"' EXIT

                        printf '%s' "$DOCKERHUB_PASSWORD" | docker login \
                            --username "$DOCKERHUB_USERNAME" \
                            --password-stdin

                        docker push "$DOCKER_IMAGE:$BUILD_NUMBER"
                        docker push "$DOCKER_IMAGE:latest"
                    '''
                }
            }
        }
    }

    post {
        always {
            junit(
                testResults: 'target/surefire-reports/*.xml,target/failsafe-reports/*.xml',
                allowEmptyResults: true
            )

            archiveArtifacts(
                artifacts: 'target/*.war,reports/dependency-check/**',
                allowEmptyArchive: true,
                fingerprint: true
            )
        }
    }
}
