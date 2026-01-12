# AT Protocol OAuth Example - Task Runner

# Default task: show available commands
default:
    @just --list

# Install dependencies
install:
    npm install

# Build library bundles
build:
    npm run build

# Start local development server (use 127.0.0.1, not localhost)
serve:
    python3 -m http.server 8080 --bind 127.0.0.1

# Install and build
setup: install build

# Clean build artifacts
clean:
    rm -rf lib/*.js lib/*.map dist

# Rebuild from scratch
rebuild: clean build

# Create distribution folder for static hosting deployment
dist: build
    #!/usr/bin/env bash
    set -euo pipefail

    # Clean and create dist folder
    rm -rf dist
    mkdir -p dist/src dist/lib

    # Copy static files
    cp index.html dist/
    cp callback.html dist/
    cp oauth-client-metadata.json dist/

    # Copy source files
    cp src/app.js dist/src/
    cp src/styles.css dist/src/

    # Copy bundled libraries
    cp lib/oauth-client-browser.js dist/lib/
    cp lib/api.js dist/lib/

    # Copy deployment README
    cp resources/dist-README.md dist/README.md

    echo "Distribution created in dist/"
    echo "Files:"
    find dist -type f | sort

# Create a zip of the dist folder
dist-zip: dist
    cd dist && zip -r ../atproto-oauth-example.zip .
    echo "Created atproto-oauth-example.zip"

# Watch for changes and rebuild (requires entr)
watch:
    find src -name '*.js' | entr -c just build

# Format check (if prettier is available)
format:
    npx prettier --write "src/**/*.{js,css}" "*.html"

# Show project structure
tree:
    @echo "Project structure:"
    @find . -type f \
        -not -path './node_modules/*' \
        -not -path './.git/*' \
        -not -path './dist/*' \
        -not -name 'package-lock.json' \
        -not -name '*.map' \
        | sort
