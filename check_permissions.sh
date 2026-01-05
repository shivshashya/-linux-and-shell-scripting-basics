#!/bin/bash

# ===============================
# check_permissions.sh
# ===============================

# Exit codes
EXIT_SUCCESS=0
EXIT_PERM_ISSUE=1
EXIT_NOT_FOUND=2
EXIT_INVALID_ARGS=3

# -------------------------------
# Argument validation
# -------------------------------
if [ $# -ne 2 ]; then
    echo "❌ Invalid arguments"
    echo "Usage: $0 <file_or_directory_path> <expected_permission>"
    exit $EXIT_INVALID_ARGS
fi

TARGET_PATH="$1"
EXPECTED_PERMS="$2"

# -------------------------------
# Validate permission format
# Must be 3-digit octal (000–777)
# -------------------------------
if ! [[ "$EXPECTED_PERMS" =~ ^[0-7]{3}$ ]]; then
    echo "❌ Invalid permission format: $EXPECTED_PERMS"
    echo "Expected a 3-digit octal value (e.g., 644, 755)"
    exit $EXIT_INVALID_ARGS
fi

# -------------------------------
# Check if file/directory exists
# -------------------------------
if [ ! -e "$TARGET_PATH" ]; then
    echo "❌ $TARGET_PATH does not exist"
    exit $EXIT_NOT_FOUND
fi

# -------------------------------
# Extract actual permissions & owner
# -------------------------------
ACTUAL_PERMS=$(stat -c %a "$TARGET_PATH")
OWNER=$(stat -c %U "$TARGET_PATH")
CURRENT_USER=$(whoami)

ISSUE_FOUND=false

# -------------------------------
# Permission comparison
# -------------------------------
if [ "$ACTUAL_PERMS" == "$EXPECTED_PERMS" ]; then
    echo "✅ $TARGET_PATH has correct permissions ($EXPECTED_PERMS)"
else
    echo "❌ $TARGET_PATH has permissions $ACTUAL_PERMS (expected $EXPECTED_PERMS)"
    ISSUE_FOUND=true
fi

# -------------------------------
# Ownership check
# -------------------------------
if [ "$OWNER" == "$CURRENT_USER" ]; then
    echo "✅ File ownership is secure"
else
    echo "❌ File owned by different user (owner: $OWNER)"
    ISSUE_FOUND=true
fi

# -------------------------------
# World-writable check (FIXED)
# -------------------------------
OTHER_PERMS=${ACTUAL_PERMS:2:1}

if (( OTHER_PERMS & 2 )); then
    echo "⚠️  WARNING: File is world-writable!"
        ISSUE_FOUND=true
        fi


        # -------------------------------
        # Final exit code
        # -------------------------------
        if [ "$ISSUE_FOUND" = true ]; then
            exit $EXIT_PERM_ISSUE
            else
                exit $EXIT_SUCCESS
                fi
                