#!/bin/bash

# Password Tool Automated Tests

SCRIPT="./password-tool.sh"

echo "===== PASSWORD TOOL TESTS ====="

# Test 1: Password generation length
password=$($SCRIPT generate 16)

if [[ ${#password} -eq 16 ]]; then
    echo "[PASS] Password generation length"
else
    echo "[FAIL] Password generation length"
fi

# Test 2: Selected character categories
password=$($SCRIPT generate 16 lower numbers)

if [[ "$password" =~ ^[a-z0-9]{16}$ ]] &&
   [[ "$password" =~ [a-z] ]] &&
   [[ "$password" =~ [0-9] ]]; then
    echo "[PASS] Selected character categories"
else
    echo "[FAIL] Selected character categories"
fi

# Test 3: Hash identification
result=$($SCRIPT identify '$6$salt$examplehash')

if [[ "$result" == *"SHA-512 crypt"* ]]; then
    echo "[PASS] Hash identification"
else
    echo "[FAIL] Hash identification"
fi

# Test 4: Help command
result=$($SCRIPT help)

if [[ "$result" == *"Usage:"* ]]; then
    echo "[PASS] Help command"
else
    echo "[FAIL] Help command"
fi

echo "===== TESTS COMPLETED ====="
