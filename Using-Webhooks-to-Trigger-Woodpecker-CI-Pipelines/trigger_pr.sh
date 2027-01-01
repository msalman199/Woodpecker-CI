#!/bin/bash

echo "Simulating GitHub pull request webhook event..."
echo "Repository: labuser/test-repo"
echo "Action: opened"
echo "PR #1: Add new feature"

# Create a feature branch to simulate PR
cd ~/test-repo
git checkout -b feature-branch

# Make changes in feature branch
echo "def new_feature():" >> app.py
echo "    return 'This is a new feature!'" >> app.py

git add app.py
git commit -m "Add new feature function"

echo "Pull request event simulated successfully!"
echo "Pipeline should be triggered for PR validation..."
