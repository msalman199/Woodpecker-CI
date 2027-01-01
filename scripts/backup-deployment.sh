#!/bin/bash

ENVIRONMENT=$1

if [ -z "$ENVIRONMENT" ]; then
    echo "Error: Environment must be specified"
    exit 1
fi

echo "Creating backup of current deployment..."

mkdir -p deployments/$ENVIRONMENT/backups

if [ -f "deployments/$ENVIRONMENT/current.json" ]; then
    CURRENT_VERSION=$(jq -r '.version' deployments/$ENVIRONMENT/current.json)
    BACKUP_FILE="deployments/$ENVIRONMENT/backups/backup-$(date +%Y%m%d-%H%M%S)-$CURRENT_VERSION.json"

    cp "deployments/$ENVIRONMENT/current.json" "$BACKUP_FILE"
    echo "Backup created: $BACKUP_FILE"
else
    echo "Warning: No current deployment found to backup"
fi

echo "Backup process completed"
