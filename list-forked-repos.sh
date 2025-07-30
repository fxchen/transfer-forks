#!/bin/bash

# Script to list all forked repositories from fxchen account
# Usage: ./list-forked-repos.sh

echo "Fetching all forked repositories from fxchen account..."
echo "=================================================="

# Get all forked repos with detailed information
gh repo list fxchen --limit 200 --json name,isFork,url,owner,parent --jq '.[] | select(.isFork == true) | {name: .name, url: .url, parent: .parent.nameWithOwner}'

echo ""
echo "Summary:"
echo "--------"

# Count total forked repos
FORK_COUNT=$(gh repo list fxchen --limit 200 --json isFork --jq '[.[] | select(.isFork == true)] | length')
echo "Total forked repositories: $FORK_COUNT"

# Save forked repo names to a file for later use
echo "Saving forked repo names to forked-repos.txt..."
gh repo list fxchen --limit 200 --json name,isFork --jq '.[] | select(.isFork == true) | .name' > forked-repos.txt

echo "Done! Forked repository names saved to forked-repos.txt"