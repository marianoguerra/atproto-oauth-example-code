# AT Protocol OAuth Example

A minimal, frontend-only OAuth example for AT Protocol (Bluesky) using vanilla JavaScript.

## Features

- OAuth 2.0 with DPoP (Demonstrating Proof-of-Possession)
- PKCE (Proof Key for Code Exchange)
- No backend required - runs entirely in the browser
- Shows authenticated user's profile, posts, followers, and following

## Project Structure

```
atproto-oauth-example/
├── index.html                  # Main HTML page
├── callback.html               # OAuth callback handler
├── oauth-client-metadata.json  # OAuth client config template
├── justfile                    # Task runner commands
├── build.js                    # esbuild bundler script
├── package.json
├── src/
│   ├── app.js                  # Main application logic
│   ├── styles.css              # Styles
│   ├── oauth-client-browser.js # Bundle entry point
│   └── api.js                  # Bundle entry point
├── lib/                        # Bundled @atproto libraries
│   ├── oauth-client-browser.js
│   └── api.js
└── resources/
    └── dist-README.md          # README included in distributions
```

## Local Development

### Prerequisites

- Node.js 18+
- [just](https://github.com/casey/just) command runner

### Setup

1. Install dependencies and build:
   ```bash
   just setup
   ```

2. Start a local server (must use `127.0.0.1`, not `localhost`):
   ```bash
   just serve
   ```

3. Open http://127.0.0.1:8080 in your browser

4. Enter your Bluesky handle and authenticate

### Loopback Mode

For local development, the app uses "loopback mode" which allows OAuth without HTTPS. This mode:
- Only works on `127.0.0.1` (not `localhost`)
- Has limited token validity (~1 day)
- Has restricted API scopes

## Deploying to Production

### 1. Create a Distribution

Use `dist-for` to generate a pre-configured distribution for your domain:

```bash
just dist-for your-domain.com/path
```

For example:
```bash
# GitHub Pages
just dist-for marianoguerra.github.io/my-app

# Custom domain
just dist-for myapp.example.com

# Subdirectory
just dist-for example.com/apps/bluesky
```

This creates a `dist/` folder with all files pre-configured for your domain.

### 2. Deploy the Files

Copy the contents of `dist/` to your static hosting. Any method works:

```bash
# Copy to a server
scp -r dist/* user@server:/var/www/myapp/

# Or use rsync
rsync -av dist/ user@server:/var/www/myapp/

# Or deploy with a CLI tool
netlify deploy --dir=dist --prod
vercel dist/
```

For GitHub Pages, you can push the `dist/` contents to a `gh-pages` branch or configure Pages to deploy from a folder.

### 3. Verify Deployment

1. Visit your deployed URL
2. Check that `oauth-client-metadata.json` is accessible at `https://your-domain/oauth-client-metadata.json`
3. Sign in with your Bluesky handle

### Requirements

- **HTTPS required** - OAuth won't work over HTTP in production
- **Exact URL match** - The domain you pass to `dist-for` must match exactly where files are served

## Customization

### Import Map

The `index.html` uses an import map to resolve `@atproto/*` packages. You can modify this to use CDN versions or different paths:

```html
<script type="importmap">
{
  "imports": {
    "@atproto/oauth-client-browser": "./lib/oauth-client-browser.js",
    "@atproto/api": "./lib/api.js"
  }
}
</script>
```

### Rebuilding Libraries

After updating `@atproto/*` packages in `package.json`:

```bash
just setup
```

## Troubleshooting

### "Invalid redirect URI" or "client_id not found"
- Verify `oauth-client-metadata.json` is accessible at `https://your-domain/oauth-client-metadata.json`
- Make sure the domain passed to `just dist-for` exactly matches where files are hosted

### OAuth works locally but not in production
- Verify all URLs use HTTPS
- Check browser console for specific error messages

### "Missing required scope"
- In loopback mode (local development), scopes are limited
- Some API calls require production deployment with full scopes
- The example uses public API endpoints as a workaround

## License

MIT
