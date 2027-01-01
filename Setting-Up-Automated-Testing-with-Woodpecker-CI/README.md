Woodpecker CI with Docker Compose, Node.js, Express, and Jest
📌 Project Overview

This project demonstrates how to install, configure, and test Woodpecker CI using Docker Compose. It also includes a sample Node.js and Express application with automated testing using Jest.

The main goal of this lab is to understand Continuous Integration (CI), create automated testing pipelines, and verify pipeline configurations before connecting them to a live Git platform.

🎯 Objectives
Install and configure Woodpecker CI using Docker Compose.
Build a sample application using Node.js and Express.
Write automated tests using Jest.
Test successful API requests.
Validate user input and handle errors.
Create Woodpecker CI pipeline configuration files.
Validate pipeline YAML files programmatically.
Simulate pipeline execution using Docker images and commands.
Understand how automated CI pipelines work.
🛠️ Technologies Used
Technology	Purpose
Node.js	JavaScript runtime environment
Express.js	Backend application framework
Jest	Automated testing framework
Docker	Containerization
Docker Compose	Managing multiple containers
Woodpecker CI	Continuous Integration automation
YAML	Pipeline configuration
📂 Project Structure
text
woodpecker-ci-lab/
│
├── docker-compose.yml
├── .woodpecker/
│   ├── test.yml
│   └── coverage.yml
│
├── src/
│   └── app.js
│
├── tests/
│   └── app.test.js
│
├── package.json
├── package-lock.json
└── README.md


Note: The directory structure above is an example. Adjust it according to your actual project files.

⚙️ Installation and Setup
1. Clone the Repository
bash
git clone <repository-url>
cd woodpecker-ci-lab

2. Install Dependencies
bash
npm install

3. Start Woodpecker CI

Use Docker Compose to start the configured services:

bash
docker compose up -d


Check running containers:

bash
docker compose ps

4. Run the Node.js Application
bash
npm start

🧪 Running Tests

Execute the Jest test suite:

bash
npm test


The test suite covers:

Successful API requests.
Input validation.
Invalid input handling.
Error handling.
Expected application responses.
📊 Test Coverage

To generate a test coverage report, run:

bash
npm test -- --coverage


The coverage report helps identify which parts of the application are covered by automated tests.

🔄 Woodpecker CI Pipeline

Woodpecker CI pipeline configuration files define automated steps for testing and coverage.

The pipeline performs the following tasks:

Checks out the project source code.
Installs the required dependencies.
Executes automated Jest tests.
Generates test coverage reports.
Reports the pipeline execution results.
✅ Pipeline Validation

Before connecting the repository to a live Git platform, the pipeline configurations were validated.

Validation included:

Checking YAML file structure.
Verifying pipeline configuration syntax programmatically.
Simulating individual pipeline steps.
Using the exact Docker images and commands defined in the pipeline.
Confirming that the automated testing commands execute correctly.

This approach helps identify configuration problems before running the pipeline through a live Git forge.

📚 What I Learned

After completing this lab, I gained practical knowledge of:

Installing and configuring Woodpecker CI.
Managing services using Docker Compose.
Developing a Node.js and Express application.
Writing automated tests using Jest.
Testing API endpoints and handling errors.
Creating YAML-based CI pipeline configurations.
Validating CI pipeline configurations.
Simulating pipeline execution using Docker.
Understanding the workflow of Continuous Integration.
🚀 Future Improvements

The project can be extended with the following improvements:

Connect the repository to GitHub, GitLab, or Gitea.
Configure automatic pipeline triggers on every Git push.
Add additional automated testing stages.
Improve test coverage.
Add code quality and linting checks.
Implement automated deployment to a staging environment.
Explore Continuous Delivery (CD) using Woodpecker CI.
🏁 Conclusion

This lab successfully demonstrated how to set up and configure Woodpecker CI using Docker Compose, develop a Node.js and Express application, and create a comprehensive Jest test suite.

It also provided hands-on experience with writing, validating, and simulating Woodpecker CI pipeline configurations.

By completing this project, I developed a practical understanding of Continuous Integration and learned how to verify automated pipelines before connecting them to a live Git forge.

The next step is to integrate the project with a real Git platform such as GitHub, GitLab, or Gitea to enable automatic pipeline execution whenever new code is pushed.

Author: Your Name
Project: Woodpecker CI Lab
Category: Continuous Integration (CI)
Tools: Docker, Docker Compose, Node.js, Express, Jest, Woodpecker CI
