#!/bin/bash
# Setup script to install git hooks

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}Installing git hooks...${NC}"

# Get the root directory of the git repository
GIT_DIR=$(git rev-parse --git-dir)

if [ $? -ne 0 ]; then
    echo "Error: Not in a git repository"
    exit 1
fi

# Configure git to use our hooks directory
git config core.hooksPath .githooks

echo -e "${GREEN}✓ Git hooks installed successfully!${NC}"
echo -e "${BLUE}Hooks are now active:${NC}"
echo "  - pre-commit: The shared light checks (no .env files, secrets, tenant names), then fast checks (formatting, compilation, credo); docs-only changes run the light checks alone"
echo "  - pre-push: Thorough checks (dialyzer, sobelow, tests) and the shared light checks"
echo "  - commit-msg: No tenant names in commit messages (shared light check)"
echo ""
echo "To bypass hooks:"
echo "  git commit --no-verify"
echo "  git push --no-verify"
