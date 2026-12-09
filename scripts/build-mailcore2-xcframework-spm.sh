#!/bin/sh

# Create XCFramework
cd "$(dirname "$0")"
./build-mailcore2-xcframework.sh

cd ../

MAILCORE_DIR="`pwd`"
BUILD_DIR="$MAILCORE_DIR/.build"
DATE="`date +"%Y-%m-%d"`"
FRAMEWORK_NAME="MailCore2.xcframework"
ARCHIVE_NAME="MailCore2-$DATE.xcframework.zip"
BASE_URL="https://github.com/MailCore/mailcore2/raw/master/bin"
FULL_URL="$BASE_URL/$ARCHIVE_NAME"
SUCCESS_MESSAGE="
-------------------
File saved at: $BUILD_DIR/$ARCHIVE_NAME
Binary Swift Package Instructions:
1. Upload new file to $FULL_URL
2. Use that URL and the checksum below in a separate binary package manifest
The repository's Package.swift builds from source.
-------------------"

# Make sure xcframework export was successful
if [[ -d "$BUILD_DIR/$FRAMEWORK_NAME" ]]; then
    cd $BUILD_DIR
    
    # Clear previous archive
    rm "$BUILD_DIR/$ARCHIVE_NAME"

    # Prepare for Distribution
    zip -r -X "$ARCHIVE_NAME" "$FRAMEWORK_NAME"
    CHECKSUM="`swift package compute-checksum "$ARCHIVE_NAME"`"

    echo "$SUCCESS_MESSAGE"
    echo "Checksum: $CHECKSUM"
fi

