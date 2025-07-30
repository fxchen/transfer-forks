#!/bin/bash

# Script to set up the fxchen-forks organization
# Usage: ./setup-forks-org.sh

ORG_NAME="fxchen-forks"

echo "🏢 Setting up organization: $ORG_NAME"
echo "====================================="

# Check if organization already exists
echo "🔍 Checking if organization '$ORG_NAME' already exists..."
if gh api "orgs/$ORG_NAME" >/dev/null 2>&1; then
    echo "✅ Organization '$ORG_NAME' already exists!"
    
    # Get organization details
    echo ""
    echo "📋 Organization Details:"
    gh api "orgs/$ORG_NAME" --jq '{
        name: .name,
        login: .login,
        description: .description,
        public_repos: .public_repos,
        created_at: .created_at
    }' | jq -r 'to_entries[] | "  \(.key): \(.value)"'
    
else
    echo "❌ Organization '$ORG_NAME' does not exist."
    echo ""
    echo "📝 Note: GitHub organizations must be created through the web interface."
    echo "   Please visit: https://github.com/organizations/new"
    echo "   Organization name: $ORG_NAME"
    echo "   Suggested description: 'Forked repositories from fxchen'"
    echo ""
    echo "   After creating the organization, run this script again to verify."
    exit 1
fi

# Show current repositories in the organization
echo ""
echo "📦 Current repositories in $ORG_NAME:"
REPO_COUNT=$(gh repo list "$ORG_NAME" --limit 100 --json name --jq '. | length')
if [[ $REPO_COUNT -eq 0 ]]; then
    echo "  (No repositories found)"
else
    gh repo list "$ORG_NAME" --limit 100 --json name,isFork --jq '.[] | "\(.name) (fork: \(.isFork))"' | sed 's/^/  /'
fi

echo ""
echo "✅ Organization setup check complete!"
echo "   Ready to transfer $REPO_COUNT existing repositories."