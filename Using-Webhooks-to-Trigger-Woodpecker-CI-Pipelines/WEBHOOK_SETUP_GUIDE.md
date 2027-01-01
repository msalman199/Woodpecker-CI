# Woodpecker CI Webhook Setup Guide

## Overview
This guide documents the webhook and pipeline configuration for automated CI/CD using Woodpecker CI.

## Components Installed
- Woodpecker CI Server (Docker container)
- Woodpecker CI Agent (Docker container)
- Git repository with sample application
- Pipeline configurations (basic and advanced)
- Webhook simulation scripts

## Pipeline Configurations

### Basic Pipeline (.woodpecker/ci.yml)
- Test stage: Runs unit tests
- Build stage: Builds application (main branch only)
- Deploy stage: Deploys application (push events only)

### Advanced Pipeline (.woodpecker/advanced-ci.yml)
- Lint stage: Code quality checks
- Test stage: Unit tests
- Security stage: Security scanning
- Build stage: Application packaging
- Deploy-staging stage: Staging deployment
- Deploy-production stage: Production deployment (tags only)
- Notify stage: Notifications

## Webhook Events Supported
- Push events (code commits)
- Pull request events (PR creation/updates)
- Tag events (releases)

## Monitoring
- Service status monitoring
- Pipeline execution logging
- Event tracking
- Troubleshooting tools

## Files Created
- ~/woodpecker-ci/docker-compose.yml
- ~/test-repo/.woodpecker/ci.yml
- ~/test-repo/.woodpecker/advanced-ci.yml
- ~/webhook-simulator/trigger_push.sh
- ~/webhook-simulator/trigger_pr.sh
- Various monitoring and troubleshooting scripts

## Usage
1. Start services: `docker-compose up -d`
2. Trigger webhook: Run simulation scripts
3. Monitor pipelines: Use dashboard and monitoring scripts
4. Troubleshoot: Run troubleshoot.sh script

Generated on: $(date)
