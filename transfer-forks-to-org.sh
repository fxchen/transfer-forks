#!/bin/bash

# Script to transfer forked repositories from fxchen to fxchen-forks organization
# Usage: ./transfer-forks-to-org.sh [--dry-run]

set -e  # Exit on any error

SOURCE_USER="fxchen"
TARGET_ORG="fxchen-forks"
DRY_RUN=false

# Check for dry-run flag
if [[ "$1" == "--dry-run" ]]; then
    DRY_RUN=true
    echo "🔍 DRY RUN MODE - No actual transfers will be performed"
    echo ""
fi

echo "🚀 Fork Transfer Script"
echo "======================"
echo "Source: $SOURCE_USER"
echo "Target: $TARGET_ORG"
echo ""

# Check if target organization exists
echo "📋 Checking if target organization '$TARGET_ORG' exists..."
if ! gh api "orgs/$TARGET_ORG" >/dev/null 2>&1; then
    echo "❌ ERROR: Organization '$TARGET_ORG' does not exist or you don't have access to it."
    echo "   Please create the organization first or check your permissions."
    exit 1
fi
echo "✅ Target organization '$TARGET_ORG' exists"

# Get all forked repositories
echo ""
echo "🔍 Fetching forked repositories from $SOURCE_USER..."
FORKED_REPOS=$(gh repo list "$SOURCE_USER" --limit 200 --json name,isFork --jq '.[] | select(.isFork == true) | .name')

if [[ -z "$FORKED_REPOS" ]]; then
    echo "❌ No forked repositories found for user $SOURCE_USER"
    exit 0
fi

# Count repos
REPO_COUNT=$(echo "$FORKED_REPOS" | wc -l | tr -d ' ')
echo "📊 Found $REPO_COUNT forked repositories to transfer"

# Create log file
LOG_FILE="fork-transfer-$(date +%Y%m%d-%H%M%S).log"
echo "📝 Logging to: $LOG_FILE"

# Function to transfer a single repository
transfer_repo() {
    local repo_name="$1"
    local full_repo_name="$SOURCE_USER/$repo_name"
    
    echo "  📦 Processing: $repo_name" | tee -a "$LOG_FILE"
    
    if [[ "$DRY_RUN" == "true" ]]; then
        echo "    🔍 [DRY RUN] Would transfer $full_repo_name to $TARGET_ORG" | tee -a "$LOG_FILE"
        return 0
    fi
    
    # Attempt to transfer the repository
    if gh api --method POST "repos/$full_repo_name/transfer" \
        --field new_owner="$TARGET_ORG" \
        --silent 2>>"$LOG_FILE"; then
        echo "    ✅ Successfully transferred $repo_name" | tee -a "$LOG_FILE"
        return 0
    else
        echo "    ❌ Failed to transfer $repo_name (see log for details)" | tee -a "$LOG_FILE"
        return 1
    fi
}

# Main transfer loop
echo ""
echo "🔄 Starting transfer process..."
echo "================================"

SUCCESS_COUNT=0
FAILED_COUNT=0

while IFS= read -r repo_name; do
    if transfer_repo "$repo_name"; then
        ((SUCCESS_COUNT++))
    else
        ((FAILED_COUNT++))
    fi
    
    # Add a small delay to avoid rate limiting
    if [[ "$DRY_RUN" == "false" ]]; then
        sleep 1
    fi
done <<< "$FORKED_REPOS"

# Summary
echo ""
echo "📈 Transfer Summary"
echo "==================="
echo "Total repositories processed: $REPO_COUNT"
echo "✅ Successful transfers: $SUCCESS_COUNT"
echo "❌ Failed transfers: $FAILED_COUNT"

if [[ "$DRY_RUN" == "true" ]]; then
    echo ""
    echo "🔍 This was a dry run. To perform actual transfers, run:"
    echo "   ./transfer-forks-to-org.sh"
else
    echo ""
    echo "📝 Detailed log saved to: $LOG_FILE"
    
    if [[ $FAILED_COUNT -gt 0 ]]; then
        echo ""
        echo "⚠️  Some transfers failed. Check the log file for details."
        echo "   Common issues:"
        echo "   - Repository already exists in target organization"
        echo "   - Insufficient permissions"
        echo "   - Rate limiting"
    fi
fi

echo ""
echo "🎉 Transfer process complete!"