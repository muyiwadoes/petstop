# Petstop – DevSecOps CI/CD Pipeline for E-commerce PetStore

Petstop is a DevSecOps engineering project focused on building a secure, automated delivery workflow for a Java web application. It brings together application builds, automated testing, code quality analysis, dependency vulnerability scanning, containerization, image security scanning, configuration management, and Kubernetes deployment.

The application used in this project is **MyBatis JPetStore 6**, an open-source Java web application maintained by the MyBatis project. The application is the workload being delivered; the DevSecOps pipeline, automation, infrastructure configuration, containerization, and deployment workflow are the focus of this project.

The project is designed around Jenkins, Maven, SonarQube, OWASP Dependency-Check, Docker, Docker Hub, Trivy, Ansible, Terraform, and Kubernetes.

> **Implementation note:** This README documents the project architecture and the intended setup and execution procedures. A tool or integration should only be considered implemented when its configuration and successful execution are present in the repository or environment. The presence of instructions here does not, by itself, mean that a deployment or pipeline execution has been completed.

---

## Table of Contents

1. [Project Objectives](#project-objectives)
2. [Technology Stack](#technology-stack)
3. [Application Architecture](#application-architecture)
4. [Project Structure](#project-structure)
5. [Infrastructure Requirements](#infrastructure-requirements)
6. [Launch an AWS EC2 Instance](#launch-an-aws-ec2-instance)
7. [Connect to the EC2 Instance](#connect-to-the-ec2-instance)
8. [Install System Dependencies](#install-system-dependencies)
9. [Clone the Repository](#clone-the-repository)
10. [Build and Test the Application](#build-and-test-the-application)
11. [Docker Configuration](#docker-configuration)
12. [Build and Run the Application with Docker](#build-and-run-the-application-with-docker)
13. [Jenkins Installation and Configuration](#jenkins-installation-and-configuration)
14. [SonarQube Installation and Configuration](#sonarqube-installation-and-configuration)
15. [OWASP Dependency-Check](#owasp-dependency-check)
16. [Docker Hub Configuration](#docker-hub-configuration)
17. [Trivy Installation and Image Scanning](#trivy-installation-and-image-scanning)
18. [Ansible Installation and Configuration](#ansible-installation-and-configuration)
19. [Kubernetes Configuration](#kubernetes-configuration)
20. [CI/CD Pipeline Workflow](#cicd-pipeline-workflow)
21. [Security Considerations](#security-considerations)
22. [Application and Service URLs](#application-and-service-urls)
23. [Troubleshooting](#troubleshooting)
24. [Implementation Status](#implementation-status)
25. [Application Attribution and Licence](#application-attribution-and-licence)

---

## Project Objectives

The primary objectives of Petstop are to:

- Automate the build and packaging of a Java web application using Maven.
- Execute application tests as part of the delivery process.
- Analyse source code quality and identify code-level issues using SonarQube.
- Identify vulnerable application dependencies using OWASP Dependency-Check.
- Package the Maven-built WAR into a Tomcat runtime image using Docker.
- Publish container images to Docker Hub.
- Scan container images for known vulnerabilities using Trivy.
- Automate infrastructure and configuration tasks using Terraform and Ansible.
- Deploy containerized workloads to Kubernetes.
- Apply security controls throughout the software delivery lifecycle.
- Document the deployment process, infrastructure requirements, and operational procedures.

## Technology Stack

| Technology | Purpose |
|---|---|
| Java | Application programming language |
| Spring MVC | Web application framework |
| MyBatis | Persistence framework |
| Maven | Build and dependency management |
| Jenkins | CI/CD automation |
| SonarQube | Static code analysis and quality assessment |
| OWASP Dependency-Check | Third-party dependency vulnerability analysis |
| Docker | Application containerization |
| Docker Hub | Container image registry |
| Trivy | Container image vulnerability scanning |
| Ansible | Configuration management and automation |
| Terraform | Infrastructure provisioning |
| Kubernetes | Container orchestration |
| AWS EC2 | Cloud-based compute environment |
| Git and GitHub | Source control and repository hosting |

## Application Architecture

### Application overview

MyBatis JPetStore is a traditional Java web application built using Spring MVC and MyBatis.

The application is packaged as a Web Application Archive (WAR) and deployed to Apache Tomcat 9.

The application is not a Spring Boot application and is not packaged as an executable JAR.

The main application characteristics are:

| Component | Configuration |
|---|---|
| Application | MyBatis JPetStore 6 |
| Build system | Maven |
| Packaging | WAR |
| Artifact | `jpetstore.war` |
| Java source compatibility | Java 8 |
| Build environment | Maven with Eclipse Temurin 21 |
| Application server | Apache Tomcat 9 |
| Deployment context | `/jpetstore` |
| Database | Embedded HSQLDB |
| Default application URL | `http://localhost:8080/jpetstore/` |

### Application request flow

```text
                 User / Browser
                        |
                        v
                HTTP / HTTPS Request
                        |
                        v
                 Apache Tomcat 9
                        |
                        v
                 Spring MVC Layer
                        |
                        v
                  MyBatis Layer
                        |
                        v
                 Embedded HSQLDB
```

### Container architecture

Jenkins builds and tests the application using Maven. Docker packages the
resulting WAR into a runtime-only Apache Tomcat 9 image.

```text
             Jenkins Pipeline
                    |
                    v
             Maven Build and Tests
                    |
                    v
             target/jpetstore.war
                    |
                    v
              Docker Build
                    |
                    v
          Tomcat 9 Runtime Image
                    |
                    v
          /webapps/jpetstore.war
                    |
                    v
              Port 8080
                    |
                    v
            JPetStore Application
```

Maven is not installed in the runtime image. Docker copies the WAR generated
by the preceding Maven build; it does not build the application again.

### Database configuration

The upstream application currently uses an embedded HSQLDB database.

The Spring application context initializes the database using SQL scripts:

```xml
<jdbc:embedded-database id="dataSource">
    <jdbc:script location="classpath:database/jpetstore-hsqldb-schema.sql"/>
    <jdbc:script location="classpath:database/jpetstore-hsqldb-dataload.sql"/>
</jdbc:embedded-database>
```

The schema script creates the database structure, while the data-load script inserts the sample application data.

A separate MySQL or PostgreSQL container is not required by the current application configuration.

The embedded database is suitable for demonstration and testing. Its persistence and suitability for production workloads must be evaluated separately before using the application as a persistent production service.


### Supported application-server profiles

The upstream Maven configuration provides Cargo profiles for running JPetStore
on several application servers.

| Maven profile | Application server |
|---|---|
| `tomcat9` | Apache Tomcat 9.0 (preferred) |
| `glassfish5` | GlassFish 5 |
| `jetty12-ee8` | Jetty 12 |
| `liberty26-ee8` | WebSphere Liberty |
| `payara5` | Payara 5 |
| `resin4` | Resin 4 |
| `tomee8` | Apache TomEE 8.0 |
| `wildfly26` | WildFly 26 |

For local testing with the preferred Tomcat 9 profile, build and verify the
application first:

    ./mvnw -B clean verify

Then start the application server through Cargo:

    ./mvnw cargo:run -P tomcat9

Open the application at:

    http://localhost:8080/jpetstore/

Press `Ctrl+C` to stop the server.

**Application-server compatibility notes:**

- GlassFish 5 requires Java 8. When necessary, specify its JDK location using
  `-Dcargo.java.home=/path/to/jdk8`.
- Payara 5 requires the Maven build to run under Java 17. The upstream
  configuration may require `-Denforcer.skip=true` when using this profile.
- Other profiles should be used with their compatible Java and application-server
  versions.

These Cargo profiles are alternative application-server testing options.
They do not change the project's primary Docker runtime, which uses Tomcat 9.

---

## Project Structure

The repository contains the MyBatis JPetStore application source code and the project-level DevSecOps configuration.

The main application files include:

```text
petstop/
│
├── .github/
│
├── .mvn/
│
├── src/
│   ├── main/
│   │   ├── java/
│   │   ├── resources/
│   │   └── webapp/
│   │
│   └── test/
│       └── java/
│
├── .dockerignore
├── .gitattributes
├── .gitignore
├── Dockerfile
├── docker-compose.yaml
├── format.xml
├── LICENSE
├── LICENSE_HEADER
├── NOTICE
├── mvnw
├── mvnw.cmd
├── pom.xml
└── README.md
```

Additional project-level files may be introduced as the DevSecOps workflow is implemented.

Examples include:

```text
Jenkinsfile
ansible/
terraform/
kubernetes/
```

These directories and files should only be added when their corresponding configurations are created.

---

## Infrastructure Requirements

The project can be operated on a local Linux machine or deployed using an AWS EC2 instance.

### Recommended environment

| Component | Requirement |
|---|---|
| Operating system | Ubuntu 24.04 LTS |
| CPU | 2 vCPUs minimum; 4 recommended |
| Memory | 8 GB recommended for combined services |
| Storage | 30 GB minimum; more recommended |
| Java | OpenJDK 21 |
| Maven | Maven 3.9.x or project Maven Wrapper |
| Docker | Docker Engine |
| Git | Git |
| Jenkins | Supported Jenkins LTS release |
| SonarQube | Compatible supported release |
| Trivy | Current supported release |
| Ansible | Current supported release |
| Terraform | Current supported release |
| Kubernetes | Compatible supported release |

Running Jenkins, SonarQube, Docker builds, and Kubernetes workloads on one small EC2 instance can cause resource contention.

For a more reliable environment, separate the CI/CD server, code analysis service, and Kubernetes worker nodes.

### Required accounts

The following accounts may be required depending on the selected deployment architecture:

- AWS account for cloud infrastructure.
- GitHub account for source control.
- Docker Hub account for container image storage.

Credentials must be stored securely and must not be committed to the repository.

---

## Launch an AWS EC2 Instance

### 1. Open the AWS EC2 console

Navigate to:

https://console.aws.amazon.com/ec2/

Select **Launch instance**.

### 2. Configure the instance

Recommended configuration:

| Setting | Value |
|---|---|
| Name | Petstop-DevSecOps |
| AMI | Ubuntu Server 24.04 LTS |
| Architecture | 64-bit x86 |
| Instance type | t3.large or a suitable equivalent |
| Storage | 30 GB or more |
| Key pair | Create or select an existing key pair |
| Network | Select the appropriate VPC and subnet |

The instance type should be adjusted according to the number of services running on the machine.

### 3. Configure the security group

Avoid opening every port to the internet.

A typical security-group configuration is:

| Port | Service | Recommended source |
|---|---|---|
| 22 | SSH | Trusted administrator IP |
| 80 | HTTP | `0.0.0.0/0` when public HTTP access is intended |
| 443 | HTTPS | `0.0.0.0/0` when public HTTPS access is intended |
| 8080 | Application / Tomcat | Restrict to trusted clients or expose through an ingress/load balancer |
| 8080 | Jenkins, if using its default port | Trusted administrator IP or VPN only |
| 9000 | SonarQube, if using its default port | Jenkins/internal network only |
| 6443 | Kubernetes API | Trusted administrator IPs and authorized cluster members only |

Do not expose Jenkins, SonarQube, SSH, or the Kubernetes API indiscriminately to the public internet.

If Jenkins is configured to use a different port, update the security-group rule accordingly.

### 4. Launch the instance

Review the configuration and select **Launch instance**.

After the instance reaches the running state, record its public IP address or DNS name.

---

## Connect to the EC2 Instance

On your local machine, navigate to the directory containing your private key.

Set the appropriate permissions:

```bash
chmod 400 petstop-key.pem
```

Connect to the instance:

```bash
ssh -i petstop-key.pem ubuntu@<EC2_PUBLIC_IP>
```

Replace `<EC2_PUBLIC_IP>` with the actual public IP address.

Update the operating system:

```bash
sudo apt update
sudo apt upgrade -y
```

---

## Install System Dependencies

Install the basic packages required for development and automation:

```bash
sudo apt update

sudo apt install -y \
    ca-certificates \
    curl \
    wget \
    gnupg \
    lsb-release \
    software-properties-common \
    unzip \
    zip \
    git \
    jq \
    make \
    build-essential
```

### Install Java 21

```bash
sudo apt install -y openjdk-21-jdk
```

Verify the installation:

```bash
java -version
javac -version
```

Set `JAVA_HOME`:

```bash
JAVA_HOME_PATH=$(dirname "$(dirname "$(readlink -f "$(command -v java)")")")

echo "export JAVA_HOME=$JAVA_HOME_PATH" >> ~/.bashrc
echo 'export PATH=$JAVA_HOME/bin:$PATH' >> ~/.bashrc

source ~/.bashrc
```

Verify:

```bash
echo "$JAVA_HOME"
```

### Maven

The repository includes a Maven Wrapper.

Use the wrapper to run Maven commands from the project root:

```bash
./mvnw --version
```

The wrapper downloads and uses the Maven version specified by the project.

A system-wide Maven installation is optional. If required:

```bash
sudo apt install -y maven
```

Verify:

```bash
mvn --version
```

---

## Clone the Repository

Install Git if it is not already installed:

```bash
sudo apt install -y git
```

Clone the repository:

```bash
git clone https://github.com/muyiwadoes/petstop.git
```

Navigate into the project:

```bash
cd petstop
```

Make the Maven Wrapper executable:

```bash
chmod +x mvnw
```

Inspect the project:

```bash
ls -la
```

The repository root contains the Maven `pom.xml`, application source code, Dockerfile, and Docker Compose configuration.

---

## Build and Test the Application

From the repository root, execute the complete Maven verification lifecycle:

```bash
chmod +x mvnw
./mvnw -B clean verify
```

This compiles the application, executes the configured unit and integration
tests, and generates the application artifact:

```text
target/jpetstore.war
```

Verify the generated WAR:

```bash
ls -lh target/jpetstore.war
```

The browser-based integration tests use Selenide and Selenium with Brave.
A compatible Brave browser installation is required on the machine or CI
agent executing these tests.

Selenium Manager can assist with browser-driver management, but it does not
install Brave itself.

### Configure the integration test URL

The default application base URL is:

```text
http://localhost:8080/jpetstore
```

For another environment, pass the URL as a Maven system property:

```bash
./mvnw -B clean verify \
    -Dapp.base.url=http://<APPLICATION_HOST>:8080/jpetstore
```

For a deployed environment:

```bash
./mvnw -B clean verify \
    -Dapp.base.url=https://<DEPLOYMENT_DOMAIN>/jpetstore
```

## Docker Configuration

Docker is used to package the application and its runtime environment into a container image.

### Install Docker Engine

Install Docker using the official Docker Engine installation instructions:

https://docs.docker.com/engine/install/ubuntu/

After installation, enable and start Docker:

```bash
sudo systemctl enable docker
sudo systemctl start docker
```

Verify the installation:

```bash
sudo docker version
sudo docker info
```

To use Docker without `sudo`, add the current user to the Docker group:

```bash
sudo usermod -aG docker "$USER"
```

Apply the group membership by logging out and back in, or by starting a new login session.

Verify:

```bash
docker ps
```

Membership of the Docker group effectively grants root-level privileges. Only trusted users should be added.

### Runtime image

The Dockerfile uses Apache Tomcat 9 with Java 21 as the application runtime.

It copies the WAR generated by Maven into Tomcat's web application directory:

```text
target/jpetstore.war
```

The application is deployed under the `/jpetstore` context path and listens
on container port `8080`.

The image includes curl for its Docker health check:

```text
http://127.0.0.1:8080/jpetstore/
```

Maven build tools are excluded from the runtime image. The application is
built and tested before Docker packages the WAR.

### Docker ignore configuration

The `.dockerignore` file excludes Git metadata, IDE files, logs, and
environment-specific files from the Docker build context.

Maven build output is excluded except for the application WAR required
by the runtime image:

```text
target/jpetstore.war
```

This keeps the Docker build context focused while ensuring the
pre-built application artifact is available to Docker.


---

## Build and Run the Application with Docker

### Build the Docker image

The Dockerfile expects the WAR artifact to exist before the image is built.

First complete the application build and test procedure above. The WAR must exist at `target/jpetstore.war`.

Build the Docker image from the repository root:

```bash
docker build -t petstop:latest .
```

In Jenkins, the preceding Maven build and test stage produces this artifact before the Docker image build stage. Do not run Maven again during containerization.

Verify the image:

```bash
docker images
```

### Run the container

```bash
docker run -d \
    --name petstop \
    -p 8080:8080 \
    --restart unless-stopped \
    petstop:latest
```

### Check the container

```bash
docker ps
```

View application logs:

```bash
docker logs petstop
```

Follow the logs:

```bash
docker logs -f petstop
```

### Access the application

Open:

```text
http://<EC2_PUBLIC_IP>:8080/jpetstore/
```

For local testing:

```text
http://localhost:8080/jpetstore/
```

The EC2 security group must permit access from the intended client network if the application is being accessed remotely.

### Stop and remove the container

```bash
docker stop petstop
docker rm petstop
```

### Docker Compose

The current `docker-compose.yaml` is:

```yaml
services:
  petstop:
    build:
      context: .
    ports:
      - "8080:8080"
    restart: unless-stopped
```

Ensure that `target/jpetstore.war` exists before starting Compose.
If it does not, complete the application build and test procedure above.

Start the service:

```bash
docker compose up -d --build
```

The Compose build uses the existing `target/jpetstore.war`; it does not run Maven. In the Jenkins pipeline, the Maven build must complete before the Docker image is built.

Check the service:

```bash
docker compose ps
```

View logs:

```bash
docker compose logs -f petstop
```

Stop the service:

```bash
docker compose down
```

---

## Jenkins Installation and Configuration

Jenkins automates the application build, testing, security analysis, containerization, and deployment workflow.

### Install Jenkins

Follow the official Jenkins installation instructions for the operating system and supported Java version:

https://www.jenkins.io/doc/book/installing/linux/

The installation procedure should use the official Jenkins package repository and signing key.

After installation:

```bash
sudo systemctl enable jenkins
sudo systemctl start jenkins
```

Check the service:

```bash
sudo systemctl status jenkins
```

Retrieve the initial administrator password:

```bash
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

Open Jenkins:

```text
http://<EC2_PUBLIC_IP>:8080
```

If Jenkins uses its default port, ensure that the application is not simultaneously trying to bind to the same host port.

The application and Jenkins should use separate host ports or separate network endpoints.

### Configure Jenkins

Complete the initial setup:

1. Enter the initial administrator password.
2. Install the suggested plugins.
3. Create the administrator account.
4. Configure the Jenkins URL.
5. Install any additional required plugins.

### Required Jenkins plugins

Install the plugins required by the implemented Jenkinsfile:

| Plugin | Purpose |
|---|---|
| Git | Source control integration |
| Pipeline | Jenkins Pipeline execution |
| GitHub Branch Source | GitHub Multibranch Pipeline branch discovery |
| SonarQube Scanner | SonarQube server integration |
| Credentials Binding | Secure credential injection |

The Jenkins JUnit and artifact archiving steps use Jenkins' built-in functionality.

Docker Pipeline, Maven Integration, OWASP Dependency-Check, and SSH Agent plugins are not required by the current Jenkinsfile. Docker, Maven, Dependency-Check, and Trivy operations are executed through shell commands and the project Maven Wrapper.

### Configure Jenkins agent requirements

The Jenkins agent executing this pipeline must have:

- Java 21 installed and available to Jenkins.
- Brave browser installed and executable for Selenium-based integration tests.
- Docker CLI installed and access to a running Docker daemon.
- Network access to GitHub, SonarQube, Docker Hub, and the required container registries.

The pipeline uses the project Maven Wrapper, so a separately configured Maven installation is not required.

If Brave is not discoverable through `PATH`, configure the `BRAVE_BINARY` environment variable with its executable path. For example:

```text
BRAVE_BINARY=/usr/bin/brave-browser
```

Ensure the Jenkins agent account has permission to execute Brave and access the Docker daemon.

### Configure SonarQube integration

Under **Manage Jenkins → System → SonarQube servers**:

1. Add a SonarQube installation.
2. Set its name to `SonarQube`.
3. Configure the SonarQube server URL.
4. Configure the authentication token using Jenkins credentials.
5. Save the configuration.

The server name must match the `withSonarQubeEnv('SonarQube')` reference in the Jenkinsfile.

### Configure Jenkins credentials

Under **Manage Jenkins → Credentials**, create the following credentials:

| Credential ID | Type | Purpose |
|---|---|---|
| `petstop-dockerhub` | Username with password | Docker Hub image publishing |

For `petstop-dockerhub`:

- Username: your Docker Hub username (`topnuch`).
- Password: a Docker Hub access token.

Configure the SonarQube authentication token in the SonarQube server integration rather than hard-coding it in the Jenkinsfile.

GitHub credentials should only be configured if the repository's access requirements need them. Never hard-code access tokens, passwords, or private keys in the Jenkinsfile.

### Create the Jenkins Multibranch Pipeline

Create a **Multibranch Pipeline** job rather than a regular Pipeline job. The Jenkinsfile uses branch-specific conditions to restrict Docker Hub publishing to the `main` branch.

1. Select **New Item** in Jenkins.
2. Enter `Petstop` as the job name.
3. Select **Multibranch Pipeline**.
4. Under **Branch Sources**, add the appropriate GitHub repository source.
5. Configure the repository URL and authentication if required.
6. Set the script path to `Jenkinsfile`.
7. Configure branch discovery to include the branches you intend to build.
8. Save the job and allow Jenkins to scan the repository.

Jenkins will discover eligible branches and create branch-specific pipeline jobs using the repository's Jenkinsfile.

### Jenkins pipeline

The Jenkinsfile implements the following stages:

```text
                    Git Checkout
                          |
                          v
          Maven Build, Tests and SonarQube
                          |
                          v
               OWASP Dependency-Check
                          |
                          v
               Trivy Filesystem Scan
                          |
                          v
                 Docker Image Build
                          |
                          v
                  Trivy Image Scan
                          |
                          v
           Docker Hub Push (main branch)
```

The Maven build, tests, and SonarQube analysis execute through one Maven invocation. Dependency-Check and Trivy run using Docker containers. Docker image publishing is restricted to the `main` branch.

The pipeline also publishes JUnit test results and archives the generated WAR file and Dependency-Check reports.

---

## SonarQube Installation and Configuration

SonarQube performs static code analysis to identify code-quality issues, maintainability problems, and security-related findings.

### Installation

SonarQube can run as a dedicated service or Docker container.

Refer to the official documentation for supported releases and host requirements:

https://docs.sonarsource.com/sonarqube-server/

Create persistent Docker volumes:

```bash
docker volume create sonarqube_data
docker volume create sonarqube_extensions
docker volume create sonarqube_logs
```

Run SonarQube:

```bash
docker run -d \\
    --name sonarqube \\
    -p 127.0.0.1:9000:9000 \\
    -v sonarqube_data:/opt/sonarqube/data \\
    -v sonarqube_extensions:/opt/sonarqube/extensions \\
    -v sonarqube_logs:/opt/sonarqube/logs \\
    sonarqube:community
```

The loopback binding restricts access to the local host. If Jenkins runs on another machine or an isolated container, configure a reachable private endpoint or secured reverse proxy and use that address in Jenkins.

Check the container:

```bash
docker ps
docker logs -f sonarqube
```

Open the interface locally:

```text
http://localhost:9000
```

The container configuration is suitable for a demonstration environment. Follow SonarQube's documented database, memory, and operating-system requirements for production deployments.

### Create and configure the SonarQube project

1. Sign in to SonarQube.
2. Create or provision the Petstop project.
3. Configure its project key and analysis permissions as required.
4. Generate an authentication token for Jenkins.
5. Store and configure the token through Jenkins' SonarQube integration.

### Configure Jenkins integration

Under **Manage Jenkins → System → SonarQube servers**:

1. Add a SonarQube server installation.
2. Set the installation name to `SonarQube`.
3. Enter the SonarQube server URL.
4. Select the Jenkins credential containing the SonarQube authentication token.
5. Save the configuration.

The installation name must match the Jenkinsfile reference:

```groovy
withSonarQubeEnv('SonarQube') {
    // Maven analysis
}
```

This integration supplies the configured server connection and authentication to the pipeline without storing the token in the repository.

### Maven analysis

The Jenkins pipeline performs the application build, tests, and SonarQube analysis in one Maven invocation:

```bash
./mvnw -B clean verify sonar:sonar "-Dselenide.browserBinary=$BRAVE_BINARY"
```

The command runs inside `withSonarQubeEnv('SonarQube')`, which uses the configured Jenkins SonarQube installation.

The analysis is performed after the Maven verification lifecycle. The Brave browser property allows the Selenium-based integration tests to use the configured Brave executable.

### SonarQube webhook

A SonarQube webhook is not required by the current Jenkinsfile because it does not wait for a Quality Gate result.

If a Quality Gate stage using Jenkins' `waitForQualityGate` step is introduced later, configure the webhook using the endpoint documented by the installed SonarQube Jenkins plugin.

Ensure SonarQube can reach the Jenkins endpoint over the intended secured network.

---

## OWASP Dependency-Check

OWASP Dependency-Check identifies known vulnerabilities in third-party application dependencies by examining dependency information against vulnerability intelligence sources, including the National Vulnerability Database (NVD).

Official documentation:

https://owasp.org/www-project-dependency-check/

### Jenkins integration

The Jenkins pipeline runs Dependency-Check using its official Docker image rather than the Maven plugin.

The implemented configuration:

- Uses `owasp/dependency-check:13.1.0`.
- Scans the project workspace.
- Identifies vulnerabilities with a CVSS score of 7.0 or higher.
- Generates HTML and JSON reports.
- Stores vulnerability database data in a persistent agent-side cache.
- Writes reports to `reports/dependency-check/`.

The equivalent container command is:

```bash
mkdir -p reports/dependency-check "$HOME/.dependency-check-data"

docker run --rm \\
    -u "$(id -u):$(id -g)" \\
    -v "$PWD:/src" \\
    -v "$PWD/reports/dependency-check:/report" \\
    -v "$HOME/.dependency-check-data:/usr/share/dependency-check/data" \\
    owasp/dependency-check:13.1.0 \\
    --project "Petstop" \\
    --scan /src \\
    --failOnCVSS 7.0 \\
    --format HTML \\
    --format JSON \\
    --out /report
```

The persistent data directory helps avoid downloading and rebuilding the vulnerability database for every scan.

### Vulnerability policy

The pipeline uses `--failOnCVSS 7.0`. Findings meeting or exceeding this threshold cause the Dependency-Check command to return a failure status, which fails the pipeline stage.

Review the generated reports to identify affected dependencies and assess available remediation options. A failed scan should be investigated rather than automatically treated as proof that the application is exploitable.

### Jenkins artifacts

The pipeline archives the generated reports through its `post` section:

```groovy
archiveArtifacts(
    artifacts: 'target/*.war,reports/dependency-check/**',
    allowEmptyArchive: true,
    fingerprint: true
)
```

The HTML report can be downloaded and reviewed from the Jenkins build artifacts. The JSON report is available for machine-readable analysis.

Database downloads and updates require network access. NVD availability, API rate limits, and database update duration can affect scan execution.

---

## Docker Hub Configuration

Docker Hub is used as the container image registry.

Official website:

https://hub.docker.com/

### Create a Docker Hub repository

1. Sign in to Docker Hub.
2. Create a repository named `petstop`.
3. Select the appropriate visibility.
4. Generate an access token for automated publishing.
5. Store the token securely in Jenkins Credentials.

### Authenticate to Docker Hub

For an interactive session:

```bash
docker login
```

For automated environments, use a credential manager or securely supplied token.

Avoid writing passwords or tokens directly into shell history.

### Tag the image

Replace `<DOCKERHUB_USERNAME>` with the Docker Hub account username:

```bash
docker tag petstop:latest <DOCKERHUB_USERNAME>/petstop:latest
```

### Push the image

```bash
docker push <DOCKERHUB_USERNAME>/petstop:latest
```

### Pull the image

```bash
docker pull <DOCKERHUB_USERNAME>/petstop:latest
```

### Run the published image

```bash
docker run -d \
    --name petstop \
    -p 8080:8080 \
    --restart unless-stopped \
    <DOCKERHUB_USERNAME>/petstop:latest
```

The image tag should be versioned for traceability in an automated pipeline.

For example:

```text
<DOCKERHUB_USERNAME>/petstop:<BUILD_NUMBER>
```

Avoid relying exclusively on the mutable `latest` tag for deployment promotion.

---

## Trivy Installation and Image Scanning

Trivy is a security scanner used to identify vulnerabilities in container images, filesystems, repositories, and other supported targets.

Official documentation:

https://trivy.dev/latest/

### Jenkins integration

The Jenkins pipeline runs Trivy through its official Docker image:

```text
aquasec/trivy:0.77.0
```

Both scans use a persistent cache directory on the Jenkins agent to reduce repeated vulnerability database downloads.

### Filesystem vulnerability scan

Before building the Docker image, Jenkins scans the project workspace for vulnerabilities.

The implemented command is:

```bash
docker run --rm \\
    -v "$WORKSPACE:/work" \\
    -v "$HOME/.cache/trivy:/root/.cache/" \\
    aquasec/trivy:0.77.0 \\
    fs \\
    --exit-code 1 \\
    --severity HIGH,CRITICAL \\
    --no-progress \\
    /work
```

The scan:

- Examines the project workspace.
- Checks for HIGH and CRITICAL vulnerabilities.
- Returns a failure status when matching findings are detected.
- Uses the Jenkins agent's persistent Trivy cache.

### Docker image vulnerability scan

After the filesystem scan succeeds, Jenkins builds the Docker image with two tags:

```text
<DOCKERHUB_USERNAME>/petstop:<BUILD_NUMBER>
<DOCKERHUB_USERNAME>/petstop:latest
```

For example:

```text
topnuch/petstop:1
topnuch/petstop:latest
```

The pipeline scans the build-number image before publishing:

```bash
docker run --rm \\
    -v /var/run/docker.sock:/var/run/docker.sock \\
    -v "$HOME/.cache/trivy:/root/.cache/" \\
    aquasec/trivy:0.77.0 \\
    image \\
    --exit-code 1 \\
    --severity HIGH,CRITICAL \\
    --no-progress \\
    "<DOCKERHUB_USERNAME>/petstop:<BUILD_NUMBER>"
```

The Docker socket mount allows Trivy to access the locally built image through the Jenkins agent's Docker daemon.

### Vulnerability policy

Both scans use:

```text
--exit-code 1
--severity HIGH,CRITICAL
```

A matching HIGH or CRITICAL finding causes the scan to return a non-zero exit status and fail the pipeline stage.

The Docker Hub publishing stage runs only on the `main` branch and is reached only when the preceding stages succeed.

A scanner finding does not automatically establish that an application is exploitable. Review findings, assess their applicability, and prioritise remediation.

### Standalone Trivy installation

For manual scanning outside Jenkins, follow the official installation instructions:

https://trivy.dev/latest/getting-started/installation/

Verify the installation:

```bash
trivy --version
```

Scan a local image:

```bash
trivy image --severity HIGH,CRITICAL <DOCKERHUB_USERNAME>/petstop:latest
```

The standalone commands are for manual analysis. The automated Jenkins pipeline uses the container-based configuration described above.

---

## Ansible Installation and Configuration

Ansible is intended for configuration management and repeatable infrastructure automation within the Petstop project.

Official documentation:

https://docs.ansible.com/

### Install Ansible

On Ubuntu:

```bash
sudo apt update
sudo apt install -y ansible
```

Verify the installation:

```bash
ansible --version
```

### Planned Ansible project structure

The following structure illustrates how configuration-management automation can be organised as the Ansible implementation is developed:

```text
ansible/
│
├── inventory/
│   └── hosts.ini
│
├── playbooks/
│   ├── install_docker.yml
│   ├── configure_jenkins.yml
│   └── deploy_application.yml
│
└── ansible.cfg
```

These are proposed files and are not currently present in the repository.

### Example inventory

An inventory can define the remote hosts managed by Ansible:

```ini
[application]
<APPLICATION_SERVER_IP> ansible_user=<SSH_USERNAME>

[jenkins]
<JENKINS_SERVER_IP> ansible_user=<SSH_USERNAME>
```

Replace the placeholders with the actual server addresses and appropriate SSH usernames.

### Connectivity verification

After configuring an inventory and SSH authentication, test connectivity:

```bash
ansible all -i inventory/hosts.ini -m ping
```

### Execute a playbook

Once a playbook has been implemented:

```bash
ansible-playbook \\
    -i inventory/hosts.ini \\
    playbooks/install_docker.yml
```

### Ansible security practices

- Use SSH keys or an approved authentication mechanism.
- Restrict private-key permissions.
- Use Ansible Vault for sensitive variables.
- Validate host identities.
- Avoid disabling SSH host-key verification.
- Never place credentials directly in playbooks.
- Use least-privilege accounts and permissions.

### Implementation status

Ansible configuration management and deployment automation remain planned components. No Ansible playbooks, inventories, or configuration files are currently included in the repository, and the existing Jenkinsfile does not execute Ansible.

---

## Kubernetes Configuration

Kubernetes is intended to provide container orchestration and deployment management for Petstop.

The planned deployment will use the published Docker image rather than rebuilding the application independently on worker nodes.

Official documentation:

https://kubernetes.io/docs/

### Kubernetes architecture

A typical Kubernetes cluster contains:

```text
                    Administrator
                          |
                          v
                    kubectl / API
                          |
                          v
                 Kubernetes Control Plane
                          |
             +------------+------------+
             |                         |
             v                         v
        Worker Node 1             Worker Node 2
             |                         |
             v                         v
        Application Pod           Application Pod
             |                         |
             +------------+------------+
                          |
                          v
                    Kubernetes Service
                          |
                          v
                    Ingress / Load
                      Balancer
                          |
                          v
                     End Users
```

### Kubernetes components

| Component | Purpose |
|---|---|
| API Server | Exposes the Kubernetes API |
| Scheduler | Assigns workloads to nodes |
| Controller Manager | Maintains cluster state |
| etcd | Stores cluster configuration and state |
| Kubelet | Manages pods on worker nodes |
| Container Runtime | Runs containers |
| kube-proxy | Implements service networking where applicable |
| Deployment | Manages application replicas |
| Service | Provides stable network access to pods |
| Ingress | Manages HTTP and HTTPS routing when an ingress controller is installed |

### Install kubectl

Follow the official installation instructions:

https://kubernetes.io/docs/tasks/tools/install-kubectl-linux/

Verify the installation:

```bash
kubectl version --client
```

### Prepare a Kubernetes cluster

A cluster can be provided through a managed Kubernetes service or a self-managed installation.

For a self-managed cluster, refer to the official kubeadm documentation:

https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/

The cluster requires:

- Compatible Kubernetes components.
- A supported container runtime.
- Correct node networking.
- A configured pod network.
- Working control-plane and worker-node communication.
- Appropriate firewall and security-group rules.

Select one cluster architecture and follow its installation requirements consistently. Do not combine Minikube, kubeadm, and managed Kubernetes setup instructions.

### Verify cluster connectivity

After configuring the cluster:

```bash
kubectl get nodes
kubectl get pods -n kube-system
kubectl get namespaces
```

### Prepare the application image

The Kubernetes Deployment will reference an image published to Docker Hub or another accessible container registry.

Image naming format:

```text
<DOCKERHUB_USERNAME>/petstop:<IMAGE_TAG>
```

Example:

```text
topnuch/petstop:1
```

Use a specific build-number tag for deployment traceability rather than relying exclusively on the mutable `latest` tag.

### Create a Kubernetes Deployment

The following is an example Deployment manifest:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: petstop
  labels:
    app: petstop
spec:
  replicas: 1
  selector:
    matchLabels:
      app: petstop
  template:
    metadata:
      labels:
        app: petstop
    spec:
      containers:
        - name: petstop
          image: <DOCKERHUB_USERNAME>/petstop:<IMAGE_TAG>
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /jpetstore/
              port: 8080
            initialDelaySeconds: 30
            periodSeconds: 10
          livenessProbe:
            httpGet:
              path: /jpetstore/
              port: 8080
            initialDelaySeconds: 60
            periodSeconds: 20
```

Replace the image placeholders with the actual Docker Hub username and image tag.

Save the manifest as:

```text
kubernetes/deployment.yaml
```

**Database consideration:** Petstop currently initializes an embedded HSQLDB database inside the application. Each pod therefore has its own database instance. The example uses one replica to avoid presenting multiple independent databases as a shared application database.

Before increasing replicas, implement an appropriate shared external database architecture and configure the application to use it.

The probe timings should also be adjusted after measuring application startup and response behaviour.

### Create a Kubernetes Service

Example Service manifest:

```yaml
apiVersion: v1
kind: Service
metadata:
  name: petstop-service
spec:
  selector:
    app: petstop
  ports:
    - protocol: TCP
      port: 80
      targetPort: 8080
  type: ClusterIP
```

Save the manifest as:

```text
kubernetes/service.yaml
```

The `ClusterIP` Service exposes the application internally within the cluster.

External access requires an appropriately configured Ingress controller, load balancer, or another approved exposure mechanism.

### Apply the manifests

From the repository root:

```bash
kubectl apply -f kubernetes/deployment.yaml
kubectl apply -f kubernetes/service.yaml
```

### Verify the deployment

```bash
kubectl get deployments
kubectl get pods
kubectl get services
```

Inspect the application pods:

```bash
kubectl describe pods -l app=petstop
```

View application logs:

```bash
kubectl logs -l app=petstop
```

### Test internal access

Forward the Service port to the local machine:

```bash
kubectl port-forward service/petstop-service 8080:80
```

Open:

```text
http://localhost:8080/jpetstore/
```

The application context path remains `/jpetstore` because the WAR is deployed under that name.

### Scale the application

After implementing a shared database architecture that supports multiple application instances, the Deployment can be scaled:

```bash
kubectl scale deployment petstop --replicas=3
```

Verify:

```bash
kubectl get deployments
kubectl get pods
```

### Implementation status

Kubernetes deployment is currently a planned project component. No Kubernetes manifests or cluster configuration files are present in the repository, and the existing Jenkinsfile does not deploy the application to Kubernetes.

---

## CI/CD Pipeline Workflow

Petstop uses Jenkins and GitHub Actions to automate application builds, testing, security analysis, containerization, and supporting repository workflows.

### Jenkins pipeline overview

The Jenkinsfile defines the following seven stages:

```text
                     Developer
                          |
                          v
                    GitHub Push
                          |
                          v
                  Jenkins Pipeline
                          |
                          v
                    Git Checkout
                          |
                          v
          Maven Build, Tests and SonarQube
                          |
                          v
               OWASP Dependency-Check
                          |
                          v
               Trivy Filesystem Scan
                          |
                          v
                 Docker Image Build
                          |
                          v
                  Trivy Image Scan
                          |
                          v
           Docker Hub Push (main branch)
```

### Stage 1: Checkout

Jenkins retrieves the repository source code using:

```groovy
checkout scm
```

The Multibranch Pipeline job discovers eligible repository branches and executes the Jenkinsfile associated with each branch.

### Stage 2: Build, Test and SonarQube Analysis

Maven resolves dependencies, compiles the application, executes unit and integration tests, packages the WAR, and invokes SonarQube analysis through one Maven invocation:

```bash
./mvnw -B clean verify sonar:sonar "-Dselenide.browserBinary=$BRAVE_BINARY"
```

Jenkins executes this command inside:

```groovy
withSonarQubeEnv('SonarQube')
```

This supplies the configured SonarQube connection and authentication environment.

A compatible Brave browser environment is required for the browser-based integration tests.

The resulting application artifact is:

```text
target/jpetstore.war
```

### Build artifact availability

The WAR generated by the Maven stage remains in the Jenkins workspace and is used by subsequent stages.

Docker packages this existing artifact without executing another Maven build.

### Stage 3: OWASP Dependency-Check

The pipeline uses `owasp/dependency-check:13.1.0` to scan the project workspace for known vulnerabilities in third-party dependencies.

The configured vulnerability threshold is:

```text
--failOnCVSS 7.0
```

The scan generates HTML and JSON reports in:

```text
reports/dependency-check/
```

### Stage 4: Trivy Filesystem Scan

Trivy `0.77.0` scans the project workspace for supported vulnerabilities.

The pipeline uses:

```text
--severity HIGH,CRITICAL
--exit-code 1
```

The stage fails when matching HIGH or CRITICAL findings are detected.

### Stage 5: Docker Image Build

Docker packages the WAR artifact produced by the Maven stage into the Tomcat runtime image.

The image is built with two tags:

```text
<DOCKERHUB_USERNAME>/petstop:<BUILD_NUMBER>
<DOCKERHUB_USERNAME>/petstop:latest
```

For example:

```text
topnuch/petstop:1
topnuch/petstop:latest
```

The build uses the project Dockerfile and does not execute Maven again.

### Stage 6: Trivy Image Scan

Trivy `0.77.0` scans the locally built image identified by its Jenkins build number.

The configured policy is:

```text
--severity HIGH,CRITICAL
--exit-code 1
```

The image must pass this security stage before the publishing stage can execute.

### Stage 7: Push to Docker Hub

The publishing stage runs only on the `main` branch.

Jenkins retrieves the `petstop-dockerhub` credential, authenticates to Docker Hub, and publishes:

```text
<DOCKERHUB_USERNAME>/petstop:<BUILD_NUMBER>
<DOCKERHUB_USERNAME>/petstop:latest
```

A temporary Docker configuration directory is used for authentication and removed when the publishing step exits.

### Post-build actions

The Jenkinsfile includes a `post` section that:

- Publishes JUnit test results from Maven Surefire and Failsafe reports.
- Archives the generated WAR artifact.
- Archives the OWASP Dependency-Check reports.
- Fingerprints archived artifacts for traceability.

### GitHub Actions workflows

GitHub Actions provides additional automation independently of the Jenkins pipeline.

| Workflow | Trigger | Purpose |
|---|---|---|
| Petstop CI | Push, pull request to `main`, manual | Builds and tests the application and uploads the WAR artifact |
| Petstop CodeQL Security Analysis | Push, pull request to `main`, weekly schedule, manual | Performs Java/Kotlin static security analysis |
| Petstop Container Support | Push, pull request, manual | Tests application compatibility across supported application servers and operating systems |
| Petstop GitHub Pages | Push to `site`, manual | Builds and publishes project documentation |
| Cleanup Old Workflow Runs | Monthly schedule, manual | Removes eligible old GitHub Actions workflow runs |

The GitHub Actions CI workflow uses Java 21 and Brave for browser-based integration testing. The support workflow preserves its multi-platform and multi-application-server test matrix.

### Deployment status

Docker image publishing is implemented in Jenkins. Kubernetes deployment and rollout verification are not yet integrated into the Jenkinsfile.

The Kubernetes deployment instructions describe the planned deployment process. They should not be interpreted as completed automated deployment stages.

---

## Security Considerations

Security controls should be applied throughout the software delivery lifecycle, from infrastructure provisioning and source-code management to application packaging and deployment.

### Infrastructure security

- Restrict SSH access to trusted administrator IP addresses or a VPN.
- Restrict Jenkins access to authorised administrators.
- Keep SonarQube on an internal or otherwise secured network.
- Restrict Kubernetes API access to authorised clients and cluster members.
- Use dedicated security groups for public load balancers, application workloads, and management services.
- Avoid unrestricted inbound rules for all protocols and ports.
- Apply operating-system security updates.
- Use encrypted storage where appropriate.
- Follow least-privilege principles when assigning infrastructure permissions.

### Application and dependency security

- Use OWASP Dependency-Check to identify vulnerable third-party dependencies.
- Review vulnerable direct and transitive dependencies before updating them.
- Keep supported application dependencies updated.
- Use SonarQube to review code-quality and security findings.
- Use GitHub CodeQL for static application security analysis.
- Review vulnerability findings and resolve or formally assess identified risks.
- Archive dependency vulnerability reports for traceability.

### Container security

- Keep Maven build tools out of the Tomcat runtime image.
- Build and test the application once, then package the resulting WAR into the runtime image.
- Run Trivy filesystem and container image scans before publishing.
- Enforce the configured HIGH and CRITICAL vulnerability thresholds.
- Use identifiable image tags, including build-specific tags.
- Avoid embedding secrets in Docker images or build arguments.
- Use a non-root runtime user where supported and appropriately configured.
- Keep base images updated and review image vulnerabilities regularly.
- Limit access to the Docker daemon because access to its socket can provide extensive host-level privileges.

### Jenkins security

- Store credentials in Jenkins Credentials rather than source control.
- Restrict access to administrative functions.
- Use role-based permissions where appropriate.
- Avoid exposing the Jenkins interface publicly without appropriate access controls.
- Do not store private keys, passwords, or access tokens in source control.
- Restrict deployment permissions to authorised pipeline jobs.
- Use temporary Docker authentication configuration and remove it after publishing.
- Ensure Jenkins agents have only the permissions required by their assigned jobs.

### Ansible security

The following controls should be applied when Ansible automation is introduced:

- Use Ansible Vault to protect sensitive variables.
- Use least-privilege accounts for remote configuration.
- Protect SSH private keys and other authentication material.
- Validate remote host identities.
- Avoid insecure permissions and disabled host-key checking.
- Store inventories and playbooks without embedding credentials.

### Kubernetes security

The following controls should be applied when the Kubernetes deployment environment is introduced:

- Restrict API server access to authorised clients.
- Apply least-privilege RBAC policies.
- Protect Kubernetes Secrets with appropriate encryption and access controls.
- Restrict pod and node network communication using network policies where supported.
- Use dedicated workload identities where supported.
- Avoid running application containers as privileged workloads.
- Apply resource requests and limits.
- Configure appropriate readiness, liveness, and startup probes.
- Monitor workload health and deployment status.

### Implementation status

Jenkins currently implements Maven build and testing, SonarQube analysis, OWASP Dependency-Check, Trivy filesystem scanning, Docker image building, Trivy image scanning, and conditional Docker Hub publishing.

GitHub Actions provides additional CI, CodeQL, multi-platform compatibility testing, documentation publishing, and workflow cleanup.

Ansible configuration management and Kubernetes deployment security are documented as planned capabilities; they are not currently executed by the Jenkins pipeline.

---

## Application and Service URLs

The following URLs are examples. Actual addresses depend on the host configuration, service ports, and deployment architecture.

| Service | Example URL |
|---|---|
| Petstop application | `http://<APPLICATION_HOST>:8080/jpetstore/` |
| Jenkins | `http://<JENKINS_HOST>:8080` |
| SonarQube | `http://<SONARQUBE_HOST>:9000` |
| Docker Hub repository | `https://hub.docker.com/r/topnuch/petstop` |
| GitHub repository | `https://github.com/muyiwadoes/petstop` |
| GitHub Actions | `https://github.com/muyiwadoes/petstop/actions` |

These addresses are reference examples, not confirmation that the corresponding services are currently deployed or publicly accessible.

Do not assume that Jenkins and the application can both use host port 8080 on the same machine. Configure distinct host ports or separate hosts.

For production-style access, use HTTPS through a properly configured reverse proxy or load balancer.

---

## Troubleshooting

### Maven build failures

Check the Java version:

```bash
java -version
```

Check the Maven Wrapper:

```bash
./mvnw --version
```

Retry the build:

```bash
./mvnw -B clean verify
```

If dependency resolution fails, check network connectivity and Maven repository availability.

### Integration test failures

Confirm that Brave is installed:

```bash
command -v brave-browser
brave-browser --version
```

If Brave is installed at a custom location, configure `BRAVE_BINARY` or pass its executable path through `-Dselenide.browserBinary`.

Check whether the application is accessible at the configured test URL.

Run the complete verification lifecycle:

```bash
./mvnw -B clean verify
```

For a remote application, specify the appropriate base URL:

```bash
./mvnw -B clean verify \
    -Dapp.base.url=http://<APPLICATION_HOST>:8080/jpetstore
```

### Docker build failures

Check Docker:

```bash
docker version
```

Check available disk space:

```bash
df -h
```

Ensure that `target/jpetstore.war` exists. If it is missing, complete the application build and test procedure before rebuilding the image.

Rebuild the Docker image without using the build cache:

```bash
docker build --no-cache -t petstop:latest .
```

### Container exits unexpectedly

Check the Compose services and container status:

```bash
docker compose ps --all
```

Inspect the application service logs:

```bash
docker compose logs --tail=100 petstop
```

Follow the application logs:

```bash
docker compose logs -f petstop
```

Check whether the host port is already in use:

```bash
sudo ss -lntp
```

### Application returns 404

Confirm that the WAR was copied into Tomcat's web application directory:

```bash
docker compose exec petstop ls -l /usr/local/tomcat/webapps/
```

Confirm the application context path:

```text
/jpetstore/
```

Inspect the application logs:

```bash
docker compose logs --tail=100 petstop
```

### Jenkins service is unavailable

Check the service:

```bash
sudo systemctl status jenkins
```

Inspect the service logs:

```bash
sudo journalctl -u jenkins -n 100 --no-pager
```

Check whether the configured Jenkins port is listening:

```bash
sudo ss -lntp
```

### SonarQube is unavailable

Check the container:

```bash
docker ps -a
```

Inspect the SonarQube container logs, replacing the name if a different container name was configured:

```bash
docker logs sonarqube
```

Confirm that the configured host port is reachable and that the SonarQube service has completed startup.

### Kubernetes deployment problems

Check the nodes:

```bash
kubectl get nodes
```

Check the pods:

```bash
kubectl get pods -o wide
```

Inspect a pod:

```bash
kubectl describe pod <POD_NAME>
```

Check application logs:

```bash
kubectl logs <POD_NAME>
```

Check deployment status:

```bash
kubectl rollout status deployment/petstop
```

Common causes include incorrect image references, unavailable registry credentials, failed readiness probes, resource constraints, and application startup errors.

---

## Implementation Status

This section distinguishes implemented project configurations from services and workflows that have not yet been executed or validated.

### Application and containerization

| Component | Implementation status |
|---|---|
| MyBatis JPetStore application source | Present in repository |
| Maven build configuration | Configured |
| Maven Wrapper | Present |
| Unit and integration test configuration | Configured |
| Configurable integration test URL | Implemented |
| Brave browser integration | Configured in CI and Jenkins build commands |
| Dockerfile | Implemented |
| Tomcat 9 runtime image | Configured |
| Docker health check | Configured |
| Docker Compose | Configured |
| Embedded HSQLDB | Configured by upstream application |

### CI/CD and security automation

| Component | Implementation status |
|---|---|
| Jenkinsfile | Implemented; pipeline execution not yet validated |
| Maven build, tests and SonarQube analysis | Configured in Jenkinsfile |
| SonarQube server connection | Referenced in Jenkinsfile; Jenkins server configuration not yet validated |
| OWASP Dependency-Check | Configured in Jenkinsfile |
| Trivy filesystem scanning | Configured in Jenkinsfile |
| Docker image build | Configured in Jenkinsfile |
| Trivy image scanning | Configured in Jenkinsfile |
| Docker Hub publishing | Configured for the `main` branch; publishing not yet validated |
| Jenkins JUnit result publishing | Configured |
| Jenkins artifact and report archiving | Configured |
| GitHub Actions CI | Configured |
| GitHub CodeQL analysis | Configured |
| Multi-platform application-server support workflow | Configured |
| GitHub Pages publishing | Configured |
| Workflow-run cleanup | Configured |

### Infrastructure and deployment automation

| Component | Implementation status |
|---|---|
| Terraform infrastructure | Not implemented in the repository |
| Ansible automation | Not implemented in the repository |
| Kubernetes manifests | Not implemented in the repository |
| Kubernetes cluster provisioning | Not implemented |
| Jenkins Kubernetes deployment | Not implemented |
| Automated deployment verification | Not implemented |
| End-to-end automated deployment | Not implemented |

### Validation status

The repository contains application, containerization, CI/CD, and security automation configurations. However, successful execution of the Jenkins pipeline, GitHub Actions workflows, image publishing, and deployment has not yet been established.

Update this section as individual components are executed and their results are verified. A configuration file alone does not establish successful execution or deployment.

---

## Application Attribution and Licence

Petstop uses **MyBatis JPetStore 6**, an open-source application maintained by the MyBatis project.

Original upstream repository:

https://github.com/mybatis/jpetstore-6

The upstream application's licence and attribution notices are retained in the repository.

Relevant files include:

```text
LICENSE
LICENSE_HEADER
NOTICE
```

The application source code serves as the workload for this DevSecOps project. Petstop does not claim authorship of the original MyBatis JPetStore application.

The project focuses on the engineering practices surrounding the application, including:

- Maven build and test automation.
- Jenkins CI/CD pipeline development.
- SonarQube code-quality analysis.
- OWASP Dependency-Check and Trivy security scanning.
- Docker containerization and Docker Hub image publishing.
- GitHub Actions automation.
- Infrastructure automation and Kubernetes deployment as planned extensions.

---

**Project:** Petstop

**Focus:** DevSecOps, CI/CD, Containerization, and Security Automation

**Application:** MyBatis JPetStore 6

**Source:** https://github.com/muyiwadoes/petstop
