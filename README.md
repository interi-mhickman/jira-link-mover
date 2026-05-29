# JIRA Link Mover

A utility to move all issue links from a source JIRA issue to a target issue using the JIRA REST API.

## Features

✅ **Clones all links** from source to target issue  
✅ **Preserves link types** (relates to, blocks, duplicates, etc.)  
✅ **Handles both directions** (outward and inward links)  
✅ **Removes originals** from source issue after cloning  
✅ **Error handling** with detailed feedback  
✅ **Color-coded output** for easy reading  

## Prerequisites

- `bash`
- `curl`
- `jq` (for JSON parsing)

### Installing Dependencies

**macOS:**
```bash
brew install curl jq
```

**Ubuntu/Debian:**
```bash
sudo apt-get install curl jq
```

**CentOS/RHEL:**
```bash
sudo yum install curl jq
```

## Setup

### 1. Generate JIRA API Token

For Atlassian Cloud (cloud.atlassian.net):
1. Go to https://id.atlassian.com/manage-profile/security/api-tokens
2. Click **Create API token**
3. Copy the token (you'll only see it once)

For JIRA Server/Data Center:
- Create a user account with appropriate permissions
- Use username:password for basic auth instead of token

### 2. Set Environment Variables

```bash
export JIRA_URL="https://your-jira-instance.atlassian.net"
export API_TOKEN="your-api-token-here"
```

### 3. Make Script Executable

```bash
chmod +x jira-link-mover.sh
```

## Usage

### Basic Usage

```bash
./jira-link-mover.sh SOURCE-123 TARGET-456
```

### With Environment Variables

```bash
export JIRA_URL="https://your-jira-instance.atlassian.net"
export API_TOKEN="your-api-token"
./jira-link-mover.sh PROJ-1 PROJ-2
```

### With Direct Parameters (One-liner)

```bash
JIRA_URL="https://your-jira-instance.atlassian.net" \
API_TOKEN="your-api-token" \
./jira-link-mover.sh SOURCE-123 TARGET-456
```

## Example Output

```
Starting JIRA Link Mover
Source Issue: PROJ-100
Target Issue: PROJ-200
JIRA URL: https://your-instance.atlassian.net

Fetching issue details...
Found 3 link(s) to move

Processing: relates to (outward) -> PROJ-101
✓ Created link on target issue
Processing: blocks (outward) -> PROJ-102
✓ Created link on target issue
Processing: is duplicated by (inward) -> PROJ-103
✓ Created link on target issue

Removing links from source issue...
Removing: relates to -> PROJ-101
✓ Link removed
Removing: blocks -> PROJ-102
✓ Link removed
Removing: is duplicated by -> PROJ-103
✓ Link removed

========== SUMMARY ==========
Total links found: 3
Links moved: 3
Links failed: 0
============================
```

## What It Does

1. **Fetches** all links from the source issue
2. **Creates** identical links on the target issue
3. **Deletes** all links from the source issue
4. **Reports** success/failure for each operation

## Supported Link Types

Works with all JIRA link types including:
- relates to
- blocks / is blocked by
- duplicates / is duplicated by
- clones / is cloned by
- relates to (custom)
- And any other custom link types

## Error Handling

The script will:
- ✗ Exit with error if source or target issue doesn't exist
- ✗ Report individual link creation/deletion failures
- ✗ Continue processing other links even if one fails
- ✗ Show HTTP status codes and error messages for debugging

## Troubleshooting

### "API_TOKEN not set"
```bash
export API_TOKEN="your-token-here"
```

### "JIRA_URL not set"
```bash
export JIRA_URL="https://your-jira-instance.atlassian.net"
```

### "Source issue not found"
- Verify the issue key is correct
- Ensure your API token has access to the project
- Check your JIRA URL

### "Failed to create link (HTTP 400)"
- The link type may not be valid
- The target issue may already have this link
- Check JIRA permissions

### "jq: command not found"
```bash
# Install jq
brew install jq  # macOS
# or
sudo apt-get install jq  # Ubuntu/Debian
```

## Permissions Required

Your JIRA user must have:
- View issue permissions on both issues
- Link issue permissions on both issues
- Project access for both issues

## API Endpoints Used

- `GET /rest/api/2/issue/{issueKey}` - Fetch issue details
- `POST /rest/api/2/issueLink` - Create link
- `DELETE /rest/api/2/issueLink/{linkId}` - Delete link

## Safety Notes

⚠️ **This script modifies your JIRA data:**
- Test with non-critical issues first
- Ensure you have backups
- Verify source/target issues are correct before running
- Links are moved (cloned + deleted from source)

## License

MIT

## Support

For issues or questions, please open an issue on GitHub.
