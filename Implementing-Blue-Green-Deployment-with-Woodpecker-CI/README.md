Blue-Green Deployment Using Docker Compose, Nginx, and Woodpecker CI
📌 Project Overview

This project demonstrates a complete Blue-Green Deployment strategy for a Node.js application using Docker Compose, Nginx, and Woodpecker CI.

The project uses two isolated application environments (Blue and Green) to minimize downtime and reduce deployment risks. Nginx acts as a reverse proxy that switches live traffic between the two environments.

Deployment, rollback, and monitoring scripts are implemented to ensure that traffic is switched only when the target environment passes its health checks.

🎯 Project Objectives
Implement a Blue-Green Deployment workflow.
Configure isolated Blue and Green environments using Docker Compose.
Set up Nginx as a reverse proxy and traffic switcher.
Create automated deployment scripts.
Implement rollback functionality.
Monitor application health before switching traffic.
Configure a Woodpecker CI pipeline.
Validate CI pipeline stages by executing them against the infrastructure.
Minimize application downtime during deployments.
🛠️ Technologies Used
Technology	Purpose
Node.js	Backend application
Docker	Application containerization
Docker Compose	Managing Blue and Green environments
Nginx	Reverse proxy and traffic management
Woodpecker CI	Continuous Integration and deployment automation
Bash	Deployment, rollback, and monitoring scripts
YAML	Docker and CI pipeline configuration
📂 Project Structure
text
blue-green-deployment/
│
├── docker-compose.yml
│
├── nginx/
│   └── nginx.conf
│
├── blue/
│   └── Dockerfile
│
├── green/
│   └── Dockerfile
│
├── scripts/
│   ├── deploy.sh
│   ├── rollback.sh
│   └── monitor.sh
│
├── .woodpecker/
│   └── pipeline.yml
│
├── package.json
├── package-lock.json
│
└── README.md


Note: This is an example structure. Update the filenames and directories according to your actual project.

🔵🟢 Understanding Blue-Green Deployment

Blue-Green Deployment is a release strategy that uses two separate production environments.

Blue Environment: The currently active application environment receiving live traffic.
Green Environment: The inactive environment where the new application version is deployed and tested.

Once the new environment passes its health checks, Nginx switches traffic to it.

If something goes wrong, traffic can be switched back to the previous environment.

Deployment Workflow
Deploy the new application version to the inactive environment.
Check the health of the new environment.
Confirm that the application is responding correctly.
Update the Nginx configuration to point to the new environment.
Reload Nginx to apply the traffic switch.
Monitor the application after deployment.
Roll back to the previous environment if necessary.
⚙️ Installation and Setup
1. Clone the Repository
bash
git clone <repository-url>
cd blue-green-deployment

2. Start Docker Compose

Start the Blue, Green, and Nginx services:

bash
docker compose up -d

3. Check Running Containers
bash
docker compose ps


Verify that the application environments and Nginx container are running.

🚀 Deployment

The deployment script handles the process of deploying a new version to the inactive environment.

Run:

bash
./scripts/deploy.sh


The deployment process:

Identifies the inactive environment.
Deploys the application.
Performs health checks.
Switches Nginx traffic after successful health verification.
Confirms the deployment status.
↩️ Rollback

If a deployment causes problems, the rollback script switches traffic back to the previous healthy environment.

Run:

bash
./scripts/rollback.sh


This helps restore the previous application version while minimizing service interruption.

📊 Monitoring

The monitoring script checks the health and availability of the application environments.

Run:

bash
./scripts/monitor.sh


Monitoring helps verify:

Application availability.
Environment health.
Service status.
Deployment stability.
🔄 Woodpecker CI Pipeline

A Woodpecker CI pipeline configuration was created to automate the Blue-Green Deployment workflow.

The pipeline follows these stages:

Build: Build the Node.js application and Docker image.
Test: Run application tests and validate the build.
Deploy: Execute the deployment script against the inactive environment.
Health Check: Verify that the new environment is healthy.
Traffic Switch: Switch Nginx traffic to the new environment.

The pipeline stages use the same operational scripts that can be executed manually.

🔍 Pipeline Validation

The Woodpecker CI pipeline was validated by executing its stages directly against the deployment infrastructure.

Validation included:

Checking pipeline configuration.
Executing build and test stages.
Running deployment scripts.
Verifying application health checks.
Testing Nginx traffic switching.
Testing rollback functionality.
Confirming that the deployment workflow behaves as expected.
📚 What I Learned

Through this lab, I gained practical experience with:

Understanding Blue-Green Deployment architecture.
Running multiple application environments with Docker Compose.
Configuring Nginx as a reverse proxy.
Switching live traffic between application environments.
Automating deployments using Bash scripts.
Implementing application health checks.
Performing rollback after unsuccessful deployments.
Monitoring application environments.
Creating Woodpecker CI pipeline configurations.
Integrating deployment scripts into CI/CD workflows.
🚀 Future Improvements

The project can be extended with the following features:

Connect the pipeline to GitHub, GitLab, or Gitea.
Configure a live Woodpecker CI server-agent setup.
Automate deployments whenever new code is pushed.
Add automated rollback after failed post-deployment smoke tests.
Improve application health checks.
Add deployment notifications.
Implement staging and production environments.
Add more advanced monitoring and logging.
🏁 Conclusion

This lab successfully demonstrated a complete Blue-Green Deployment workflow for a Node.js application using Docker Compose, Nginx, and Woodpecker CI.

Two isolated application environments were configured, allowing live traffic to switch between Blue and Green environments with minimal downtime.

Deployment, rollback, and monitoring scripts were implemented and tested to ensure that traffic only switches after the target environment passes its health checks.

The lab also provided practical knowledge of how Nginx configuration reloads affect traffic switching and how CI pipeline stages can automate the same operational tasks performed manually.

The next step is to integrate the pipeline with a real Git forge and a live Woodpecker CI server-agent setup, while exploring automated rollback using post-deployment smoke tests.

Author: Your Name
Project: Blue-Green Deployment Lab
Category: CI/CD and Deployment Automation
Technologies: Node.js, Docker, Docker Compose, Nginx, Woodpecker CI, Bash
