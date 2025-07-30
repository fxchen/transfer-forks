# GitHub Fork Management Scripts

This collection of scripts helps you analyze and transfer forked repositories from your personal account to a dedicated organization.

## Scripts Overview

### 1. `list-forked-repos.sh`
Lists all forked repositories from the fxchen account.

**Usage:**
```bash
./list-forked-repos.sh
```

**Output:**
- Displays all forked repos with their parent information
- Shows total count of forked repositories
- Saves forked repo names to `forked-repos.txt`

### 2. `setup-forks-org.sh` 
Checks if the target organization exists and shows its current state.

**Usage:**
```bash
./setup-forks-org.sh
```

**What it does:**
- Verifies `fxchen-forks` organization exists
- Shows organization details and current repositories
- Provides instructions if organization needs to be created

### 3. `transfer-forks-to-org.sh`
Transfers all forked repositories to the `fxchen-forks` organization.

**Usage:**
```bash
# Dry run (preview what will happen)
./transfer-forks-to-org.sh --dry-run

# Actual transfer
./transfer-forks-to-org.sh
```

**Features:**
- Dry run mode to preview transfers
- Progress tracking and logging
- Error handling and retry logic
- Rate limiting protection
- Detailed transfer summary

## Prerequisites

1. **GitHub CLI installed and authenticated:**
   ```bash
   gh auth status
   ```

2. **Create the target organization:**
   - Visit: https://github.com/organizations/new
   - Organization name: `fxchen-forks`
   - Description: "Forked repositories from fxchen"

3. **Permissions:**
   - Admin access to repositories you want to transfer
   - Permission to create repositories in the target organization

## Step-by-Step Usage

### Step 1: List Your Forked Repositories
```bash
./list-forked-repos.sh
```
This will show you all your forked repos and save the list for reference.

### Step 2: Set Up Target Organization
```bash
./setup-forks-org.sh
```
If the organization doesn't exist, follow the instructions to create it.

### Step 3: Preview the Transfer (Recommended)
```bash
./transfer-forks-to-org.sh --dry-run
```
This shows what will happen without making any changes.

### Step 4: Perform the Transfer
```bash
./transfer-forks-to-org.sh
```
This will transfer all your forked repositories to the organization.

## Important Notes

### What Gets Transferred
- Repository code and history
- Issues and pull requests
- Wiki content
- Stars and watchers
- Webhooks, secrets, and deploy keys

### What Doesn't Transfer
- Classic GitHub Projects (if any)
- Some organization-specific settings

### After Transfer
- Original repository URLs will redirect to the new location
- You'll need to update any local git remotes:
  ```bash
  git remote set-url origin https://github.com/fxchen-forks/repo-name.git
  ```

### Potential Issues
- **Repository already exists:** The script will skip repos that already exist in the target organization
- **Permission errors:** Ensure you have admin access to repositories and the target organization
- **Rate limiting:** The script includes delays to avoid GitHub API rate limits

## Troubleshooting

### Common Errors

1. **"Organization does not exist"**
   - Create the organization at https://github.com/organizations/new
   - Run `./setup-forks-org.sh` to verify

2. **"Permission denied"**
   - Ensure you have admin access to the repository
   - Check you can create repositories in the target organization

3. **"Repository already exists"**
   - The repository may have been transferred previously
   - Check the organization for existing repositories

### Logs
Transfer operations are logged to files named `fork-transfer-YYYYMMDD-HHMMSS.log` for debugging.

## GitHub API Limitations

- Repository transfers use the GitHub REST API
- Rate limits apply (5000 requests per hour for authenticated users)
- The transfer API is stable but some edge cases may occur

## Recovery

If something goes wrong, you can:
1. Check the log files for specific error details
2. Manually transfer individual repositories through the GitHub web interface
3. Use the GitHub support if you encounter API issues

## Security Considerations

- These scripts use the GitHub CLI which respects your authentication
- No credentials are stored in the scripts
- All transfers maintain repository privacy settings
- Webhooks and secrets are preserved during transfer