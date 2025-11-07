#!/bin/bash

# Set the base directory
BASE_DIR=~/junk
mkdir -p $BASE_DIR

# Create directories to mimic a coding project structure
mkdir -p $BASE_DIR/{src,bin,lib,include,docs,tests}
mkdir -p $BASE_DIR/src/{main,util,models,controllers}
mkdir -p $BASE_DIR/tests/{unit,integration}

# Function to create a file with a specified size in bytes
create_file() {
  dd if=/dev/urandom of=$1 bs=1M count=$2 status=none
}

# Create large files in each directory to total approximately 40GB
# Adjust the sizes to balance the total size
create_file $BASE_DIR/README.md 1       # 1 MB
create_file $BASE_DIR/docs/user_guide.md 10  # 10 MB
create_file $BASE_DIR/src/main/main.c 500  # 500 MB
create_file $BASE_DIR/src/util/utils.c 500  # 500 MB
create_file $BASE_DIR/src/models/model.c 500  # 500 MB
create_file $BASE_DIR/src/controllers/controller.c 500  # 500 MB
create_file $BASE_DIR/tests/unit/test_main.c 500  # 500 MB
create_file $BASE_DIR/tests/integration/test_integration.c 500  # 500 MB
create_file $BASE_DIR/lib/library.so 1000  # 1 GB
create_file $BASE_DIR/include/header.h 10  # 10 MB
create_file $BASE_DIR/bin/executable 1000  # 1 GB

# Create additional large files to reach approximately 40GB
for i in {1..30}; do
  create_file $BASE_DIR/src/main/file_$i.c 1000  # 1 GB each
done

# Check the total size
du -sh $BASE_DIR

echo "Done creating ~40GB of files under $BASE_DIR"
