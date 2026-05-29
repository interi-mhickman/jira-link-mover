#!/bin/bash

################################################################################
# JIRA Link Mover - REST API Version
# Moves all issue links from a source issue to a target issue
# Then removes links from the source issue
################################################################################

# Configuration
JIRA_URL="${JIRA_URL:-https://your-jira-instance.atlassian.net}"
API_TOKEN="${API_TOKEN:-your-api-token}"
SOURCE_ISSUE="${1:-SOURCE-123}"
TARGET_ISSUE="${2:-TARGET-456}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Validation
if [ -z "$API_TOKEN" ] || [ "$API_TOKEN" = "your-api-token" ]; then
    echo -e "${RED}Error: API_TOKEN not set. Set it via: export API_TOKEN='your-token'${NC}"
    exit 1
fi

if [ -z "$JIRA_URL" ] || [ "$JIRA_URL" = "https://your-jira-instance.atlassian.net" ]; then
    echo -e "${RED}Error: JIRA_URL not set. Set it via: export JIRA_URL='https://your-url'${NC}"
    exit 1
fi

echo -e "${YELLOW}Starting JIRA Link Mover${NC}"
echo "Source Issue: $SOURCE_ISSUE"
echo "Target Issue: $TARGET_ISSUE"
echo "JIRA URL: $JIRA_URL"
echo ""

# Fetch source issue details
echo -e "${YELLOW}Fetching issue details...${NC}"
SOURCE_RESPONSE=$(curl -s -u ":$API_TOKEN" \
    "$JIRA_URL/rest/api/2/issue/$SOURCE_ISSUE?expand=changelog")

# Check if source issue exists
if echo "$SOURCE_RESPONSE" | jq -e '.errorMessages' > /dev/null 2>&1; then
    echo -e "${RED}Error: Source issue not found or API error${NC}"
    echo "$SOURCE_RESPONSE" | jq '.errorMessages'
    exit 1
fi

# Fetch target issue to verify it exists
TARGET_RESPONSE=$(curl -s -u ":$API_TOKEN" \
    "$JIRA_URL/rest/api/2/issue/$TARGET_ISSUE")

if echo "$TARGET_RESPONSE" | jq -e '.errorMessages' > /dev/null 2>&1; then
    echo -e "${RED}Error: Target issue not found${NC}"
    echo "$TARGET_RESPONSE" | jq '.errorMessages'
    exit 1
fi

# Extract links
LINKS=$(echo "$SOURCE_RESPONSE" | jq -r '.fields.issuelinks // []')
LINK_COUNT=$(echo "$LINKS" | jq 'length')

if [ "$LINK_COUNT" -eq 0 ]; then
    echo -e "${YELLOW}No links found on source issue${NC}"
    exit 0
fi

echo -e "${GREEN}Found $LINK_COUNT link(s) to move${NC}"
echo ""

MOVED_COUNT=0
FAILED_COUNT=0
LINK_IDS_TO_DELETE=()

# Process each link
echo "$LINKS" | jq -c '.[]' | while read -r link; do
    LINK_ID=$(echo "$link" | jq -r '.id')
    LINK_TYPE=$(echo "$link" | jq -r '.type.name')
    
    # Determine link direction
    if echo "$link" | jq -e '.outwardIssue' > /dev/null 2>&1; then
        LINKED_ISSUE=$(echo "$link" | jq -r '.outwardIssue.key')
        DIRECTION="outward"
    else
        LINKED_ISSUE=$(echo "$link" | jq -r '.inwardIssue.key')
        DIRECTION="inward"
    fi
    
    echo -e "${YELLOW}Processing: $LINK_TYPE ($DIRECTION) -> $LINKED_ISSUE${NC}"
    
    # Create new link on target issue
    if [ "$DIRECTION" = "outward" ]; then
        CREATE_RESPONSE=$(curl -s -w "\n%{http_code}" -X POST \
            -u ":$API_TOKEN" \
            -H "Content-Type: application/json" \
            -d "{
                \"type\": {\"name\": \"$LINK_TYPE\"},
                \"inwardIssue\": {\"key\": \"$TARGET_ISSUE\"},
                \"outwardIssue\": {\"key\": \"$LINKED_ISSUE\"}
            }" \
            "$JIRA_URL/rest/api/2/issueLink")
    else
        CREATE_RESPONSE=$(curl -s -w "\n%{http_code}" -X POST \
            -u ":$API_TOKEN" \
            -H "Content-Type: application/json" \
            -d "{
                \"type\": {\"name\": \"$LINK_TYPE\"},
                \"inwardIssue\": {\"key\": \"$LINKED_ISSUE\"},
                \"outwardIssue\": {\"key\": \"$TARGET_ISSUE\"}
            }" \
            "$JIRA_URL/rest/api/2/issueLink")
    fi
    
    HTTP_CODE=$(echo "$CREATE_RESPONSE" | tail -n1)
    BODY=$(echo "$CREATE_RESPONSE" | head -n-1)
    
    if [ "$HTTP_CODE" = "201" ]; then
        echo -e "${GREEN}✓ Created link on target issue${NC}"
        LINK_IDS_TO_DELETE+=("$LINK_ID")
        ((MOVED_COUNT++))
    else
        echo -e "${RED}✗ Failed to create link (HTTP $HTTP_CODE)${NC}"
        echo "$BODY" | jq '.' 2>/dev/null || echo "$BODY"
        ((FAILED_COUNT++))
    fi
done

echo ""
echo -e "${YELLOW}Removing links from source issue...${NC}"

# Read the link IDs from the main process
LINKS=$(echo "$SOURCE_RESPONSE" | jq -r '.fields.issuelinks // []')

echo "$LINKS" | jq -c '.[]' | while read -r link; do
    LINK_ID=$(echo "$link" | jq -r '.id')
    LINK_TYPE=$(echo "$link" | jq -r '.type.name')
    
    if echo "$link" | jq -e '.outwardIssue' > /dev/null 2>&1; then
        LINKED_ISSUE=$(echo "$link" | jq -r '.outwardIssue.key')
    else
        LINKED_ISSUE=$(echo "$link" | jq -r '.inwardIssue.key')
    fi
    
    echo -e "${YELLOW}Removing: $LINK_TYPE -> $LINKED_ISSUE${NC}"
    
    DELETE_RESPONSE=$(curl -s -w "\n%{http_code}" -X DELETE \
        -u ":$API_TOKEN" \
        "$JIRA_URL/rest/api/2/issueLink/$LINK_ID")
    
    HTTP_CODE=$(echo "$DELETE_RESPONSE" | tail -n1)
    
    if [ "$HTTP_CODE" = "204" ]; then
        echo -e "${GREEN}✓ Link removed${NC}"
    else
        echo -e "${RED}✗ Failed to remove link (HTTP $HTTP_CODE)${NC}"
    fi
done

echo ""
echo -e "${GREEN}========== SUMMARY ==========${NC}"
echo -e "Total links found: ${YELLOW}$LINK_COUNT${NC}"
echo -e "Links moved: ${GREEN}$MOVED_COUNT${NC}"
echo -e "Links failed: ${RED}$FAILED_COUNT${NC}"
echo -e "${GREEN}============================${NC}"

if [ "$FAILED_COUNT" -gt 0 ]; then
    exit 1
else
    exit 0
fi