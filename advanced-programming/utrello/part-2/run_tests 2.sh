#!/bin/bash

# Set executable name
EXEC=UTrello

# Set test folder
TEST_DIR=tests
CSV_DIR=csvs
NUM_TESTS=15

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m' 

passed=0

echo "Running tests..."

for i in $(seq -w 1 $NUM_TESTS); do
    INPUT="$TEST_DIR/$i/$i.in"
    EXPECTED="$TEST_DIR/$i/$i.out"
    CSV_FILE="holidays.csv"
    mkdir -p "$i"
    OUTPUT="$i/tmp.out"

    if [ ! -f "$INPUT" ] || [ ! -f "$EXPECTED" ] || [ ! -f "$CSV_FILE" ]; then
        echo -e "${RED}Test $i: Missing input/output or CSV file${NC}"
        continue
    fi

    # Run the program with CSV file as argument
    ./$EXEC "$CSV_FILE" < "$INPUT" > "$OUTPUT"

    # Compare output
    if diff -w -q "$OUTPUT" "$EXPECTED" > /dev/null; then
        echo -e "${GREEN}Test $i: Passed ✅${NC}"
        ((passed++))
    else
        echo -e "${RED}Test $i: Failed ❌${NC}"
        echo "----- Diff Output -----"
        diff "$OUTPUT" "$EXPECTED"
        echo "------------------------"
    fi
done

echo -e "\n$passed/$NUM_TESTS tests passed."