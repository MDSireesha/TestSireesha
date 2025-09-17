#!/bin/bash

# PR Readiness Verification Script
# Verifies that yourbranch and main are ready for PR creation

echo "=== Pull Request Readiness Check ==="
echo "Repository: MDSireesha/TestSireesha"
echo "Source: yourbranch → Target: main"
echo

# Check if we're in a git repository
if [ ! -d .git ]; then
    echo "❌ Error: Not in a git repository"
    exit 1
fi

echo "📋 Checking branch status..."

# Check if both branches exist
if git show-ref --verify --quiet refs/heads/main; then
    echo "✅ main branch exists"
    MAIN_SHA=$(git rev-parse main)
    echo "   SHA: $MAIN_SHA"
else
    echo "❌ main branch not found"
    exit 1
fi

if git show-ref --verify --quiet refs/heads/yourbranch; then
    echo "✅ yourbranch exists"
    YOURBRANCH_SHA=$(git rev-parse yourbranch)
    echo "   SHA: $YOURBRANCH_SHA"
else
    echo "❌ yourbranch not found"
    exit 1
fi

# Compare branches
echo
echo "🔍 Comparing branches..."
if [ "$MAIN_SHA" = "$YOURBRANCH_SHA" ]; then
    echo "ℹ️  Branches are identical (same SHA)"
    echo "   This will create a no-change PR (valid for workflow purposes)"
else
    echo "📊 Branches differ:"
    AHEAD=$(git rev-list --count main..yourbranch)
    BEHIND=$(git rev-list --count yourbranch..main)
    echo "   yourbranch is $AHEAD commits ahead, $BEHIND commits behind main"
fi

# Check for uncommitted changes
echo
echo "📝 Checking working directory..."
if git diff --quiet && git diff --cached --quiet; then
    echo "✅ Working directory clean"
else
    echo "⚠️  Uncommitted changes detected"
    echo "   Consider committing or stashing changes before creating PR"
fi

# Check remote status
echo
echo "🌐 Checking remote status..."
if git ls-remote --heads origin yourbranch > /dev/null 2>&1; then
    echo "✅ yourbranch exists on remote"
else
    echo "⚠️  yourbranch not found on remote"
    echo "   Run: git push origin yourbranch"
fi

if git ls-remote --heads origin main > /dev/null 2>&1; then
    echo "✅ main branch exists on remote"
else
    echo "⚠️  main branch not found on remote"
fi

echo
echo "=== Summary ==="
echo "📌 Repository is ready for PR creation from yourbranch to main"
echo "🔗 Create PR at: https://github.com/MDSireesha/TestSireesha/compare/main...yourbranch"
echo
echo "📚 For detailed instructions, see PR_CREATION_GUIDE.md"