#!/bin/bash

echo "Simulating GitHub push webhook event..."
echo "Repository: labuser/test-repo"
echo "Branch: main"
echo "Commit: Add new feature"

# Simulate webhook trigger by creating a pipeline manually
cd ~/test-repo

# Create a new commit to trigger pipeline
echo "# Updated at $(date)" >> README.md
git add README.md
git commit -m "Trigger pipeline: $(date)"

echo "Push event simulated successfully!"
echo "Pipeline should be triggered automatically..."
