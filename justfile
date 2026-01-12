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
    echo ""
    echo "NOTE: Run 'just dist-for <domain>' to create a pre-configured dist"
    echo "Example: just dist-for marianoguerra.github.io/atproto-oauth-example"

# Create distribution pre-configured for a specific domain
dist-for domain: build
    #!/usr/bin/env bash
    set -euo pipefail

    DOMAIN="{{domain}}"
    echo "Creating distribution for: https://${DOMAIN}"

    # Clean and create dist folder
    rm -rf dist
    mkdir -p dist/src dist/lib

    # Copy and configure oauth-client-metadata.json
    sed "s|YOUR_DOMAIN|${DOMAIN}|g" oauth-client-metadata.json > dist/oauth-client-metadata.json

    # Copy and configure src/app.js (enable production mode)
    sed -e "s|YOUR_DOMAIN|${DOMAIN}|g" \
        -e 's|clientMetadata: undefined,|// clientMetadata: undefined, // Disabled for production|' \
        -e 's|// clientMetadata: {|clientMetadata: {|' \
        -e 's|//   client_id:|  client_id:|' \
        -e 's|//   client_name:|  client_name:|' \
        -e "s|//   redirect_uris:.*|  redirect_uris: ['https://${DOMAIN}/', 'https://${DOMAIN}/callback.html'],|" \
        -e 's|//   scope:|  scope:|' \
        -e 's|//   grant_types:|  grant_types:|' \
        -e 's|//   response_types:|  response_types:|' \
        -e 's|//   token_endpoint_auth_method:|  token_endpoint_auth_method:|' \
        -e 's|//   dpop_bound_access_tokens:|  dpop_bound_access_tokens:|' \
        -e 's|// }|}|' \
        src/app.js > dist/src/app.js

    # Copy other files as-is
    cp index.html dist/
    cp callback.html dist/
    cp src/styles.css dist/src/
    cp lib/oauth-client-browser.js dist/lib/
    cp lib/api.js dist/lib/
    cp resources/dist-README.md dist/README.md

    echo ""
    echo "Distribution created in dist/ for https://${DOMAIN}"
    echo ""
    echo "Configured URLs:"
    echo "  client_id: https://${DOMAIN}/oauth-client-metadata.json"
    echo "  redirect:  https://${DOMAIN}/"
    echo "  callback:  https://${DOMAIN}/callback.html"
    echo ""
    echo "Files:"
    find dist -type f | sort

# Create a zip of the dist folder
dist-zip: dist
    cd dist && zip -r ../atproto-oauth-example.zip .
    echo "Created atproto-oauth-example.zip"

# Create a pre-configured zip for a specific domain
dist-zip-for domain: (dist-for domain)
    cd dist && zip -r ../atproto-oauth-example.zip .
    echo "Created atproto-oauth-example.zip for {{domain}}"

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
