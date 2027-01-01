#!/bin/bash

ACTION=$1
VERSION=$2

case $ACTION in
    "list")
        echo "Available pipeline versions:"
        git tag -l "v*" | sort -V
        ;;
    "current")
        echo "Current pipeline version:"
        git describe --tags --exact-match HEAD 2>/dev/null || echo "No version tag on current commit"
        ;;
    "create")
        if [ -z "$VERSION" ]; then
            echo "Error: Version must be specified for creation"
            exit 1
        fi
        echo "Creating new pipeline version $VERSION"
        git tag -a $VERSION -m "Pipeline version $VERSION"
        ;;
    *)
        echo "Usage: $0 {list|current|create} [version]"
        echo "  list    - List all available pipeline versions"
        echo "  current - Show current pipeline version"
        echo "  create  - Create new pipeline version tag"
        exit 1
        ;;
esac
