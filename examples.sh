#!/bin/bash

################################################################################
# JIRA Link Mover - Usage Examples
################################################################################

echo "JIRA Link Mover - Usage Examples"
echo "================================="
echo ""

# Example 1: Basic usage with environment variables
echo "Example 1: Set environment variables and run"
echo "--------------------------------------------"
echo 'export JIRA_URL="https://mycompany.atlassian.net"'
echo 'export API_TOKEN="abcd1234efgh5678ijkl9012mnop3456"'
echo './jira-link-mover.sh PROJ-100 PROJ-200'
echo ""

# Example 2: One-liner with inline variables
echo "Example 2: One-liner with all parameters"
echo "------------------------------------------"
echo 'JIRA_URL="https://mycompany.atlassian.net" API_TOKEN="your-token" ./jira-link-mover.sh PROJ-100 PROJ-200'
echo ""

# Example 3: Using with configuration file
echo "Example 3: Create a config file"
echo "------------------------------"
echo "Create file: jira-config.sh"
echo ""
echo 'cat > jira-config.sh << "EOF"'
echo 'export JIRA_URL="https://mycompany.atlassian.net"'
echo 'export API_TOKEN="your-api-token"'
echo 'EOF'
echo ""
echo "Then run:"
echo 'source jira-config.sh'
echo './jira-link-mover.sh PROJ-100 PROJ-200'
echo ""

# Example 4: Moving multiple issues in a loop
echo "Example 4: Batch move links from multiple source issues"
echo "-------------------------------------------------------"
echo 'for source in PROJ-100 PROJ-101 PROJ-102; do'
echo '  ./jira-link-mover.sh "$source" PROJ-200'
echo 'done'
echo ""

# Example 5: Moving links from one project to another
echo "Example 5: Consolidate issues from one project to another"
echo "---------------------------------------------------------"
echo '# Move all links from OLD-PROJ issues to NEW-PROJ issues'
echo './jira-link-mover.sh OLD-PROJ-1 NEW-PROJ-1'
echo './jira-link-mover.sh OLD-PROJ-2 NEW-PROJ-1'
echo './jira-link-mover.sh OLD-PROJ-3 NEW-PROJ-1'
echo ""

# Example 6: Using jq to parse and automate
echo "Example 6: Advanced - Parse issue keys from search results"
echo "----------------------------------------------------------"
echo '# Get all issues from a project and move links to a target'
echo 'export JIRA_URL="https://mycompany.atlassian.net"'
echo 'export API_TOKEN="your-token"'
echo 'TARGET="PROJ-200"'
echo ''
echo 'ISSUES=$(curl -s -u ":$API_TOKEN" \'
echo '  "$JIRA_URL/rest/api/2/search?jql=project=OLDPROJ&maxResults=50" | \'
echo '  jq -r \'.issues[].key\')'
echo ''
echo 'for issue in $ISSUES; do'
echo '  ./jira-link-mover.sh "$issue" "$TARGET"'
echo 'done'
echo ""

# Example 7: With error logging
echo "Example 7: Run with logging"
echo "---------------------------"
echo './jira-link-mover.sh PROJ-100 PROJ-200 2>&1 | tee link-move-$(date +%Y%m%d_%H%M%S).log'
echo ""

# Example 8: Dry-run preview (show what would be moved)
echo "Example 8: Preview links before moving (dry-run)"
echo "-----------------------------------------------"
echo '# This shows what would be moved without actually moving it'
echo 'curl -s -u ":$API_TOKEN" \'
echo '  "$JIRA_URL/rest/api/2/issue/PROJ-100" | jq \'.fields.issuelinks'
echo ""
