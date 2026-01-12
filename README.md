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
├── oauth-client-metadata.json  # OAuth client config (for production)
├── src/
│   ├── app.js                  # Main application logic
│   ├── styles.css              # Styles
│   ├── oauth-client-browser.js # Bundle entry point
│   └── api.js                  # Bundle entry point
├── lib/                        # Bundled @atproto libraries
│   ├── oauth-client-browser.js
│   └── api.js
├── package.json
└── build.js                    # esbuild bundler script
```

## Local Development

### Prerequisites

- Node.js 18+
- npm

### Setup

1. Install dependencies:
   ```bash
   npm install
   ```

2. Build the library bundles:
   ```bash
   npm run build
   ```

3. Start a local server (must use `127.0.0.1`, not `localhost`):
   ```bash
   npm run serve
   # Or manually:
   python3 -m http.server 8080 --bind 127.0.0.1
   ```

4. Open http://127.0.0.1:8080 in your browser

5. Enter your Bluesky handle and authenticate

### Loopback Mode

For local development, the app uses "loopback mode" which allows OAuth without HTTPS. This mode:
- Only works on `127.0.0.1` (not `localhost`)
- Has limited token validity (~1 day)
- Has restricted API scopes

## Deploying to GitHub Pages

### 1. Update OAuth Client Metadata

Edit `oauth-client-metadata.json` with your GitHub Pages domain:

```json
{
  "client_id": "https://YOUR_USERNAME.github.io/YOUR_REPO/oauth-client-metadata.json",
  "client_name": "My AT Protocol App",
  "client_uri": "https://YOUR_USERNAME.github.io/YOUR_REPO",
  "redirect_uris": [
    "https://YOUR_USERNAME.github.io/YOUR_REPO/",
    "https://YOUR_USERNAME.github.io/YOUR_REPO/callback.html"
  ],
  "scope": "atproto",
  "grant_types": ["authorization_code", "refresh_token"],
  "response_types": ["code"],
  "token_endpoint_auth_method": "none",
  "application_type": "web",
  "dpop_bound_access_tokens": true
}
```

### 2. Update App Configuration

Edit `src/app.js` to use production mode. Replace the client initialization:

```javascript
const client = new BrowserOAuthClient({
  handleResolver: 'https://bsky.social',
  // Comment out loopback mode:
  // clientMetadata: undefined,
  // Enable production mode:
  clientMetadata: {
    client_id: 'https://YOUR_USERNAME.github.io/YOUR_REPO/oauth-client-metadata.json',
    client_name: 'My AT Protocol App',
    redirect_uris: [
      'https://YOUR_USERNAME.github.io/YOUR_REPO/',
      'https://YOUR_USERNAME.github.io/YOUR_REPO/callback.html'
    ],
    scope: 'atproto',
    grant_types: ['authorization_code', 'refresh_token'],
    response_types: ['code'],
    token_endpoint_auth_method: 'none',
    dpop_bound_access_tokens: true,
  }
})
```

### 3. Deploy to GitHub Pages

Option A: Deploy from `main` branch

1. Push all files to your GitHub repository
2. Go to Settings → Pages
3. Set source to "Deploy from a branch"
4. Select `main` branch and `/ (root)` folder
5. Save and wait for deployment

Option B: Using GitHub Actions

Create `.github/workflows/deploy.yml`:

```yaml
name: Deploy to GitHub Pages

on:
  push:
    branches: [main]

permissions:
  contents: read
  pages: write
  id-token: write

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-node@v4
        with:
          node-version: '20'

      - run: npm install
      - run: npm run build

      - uses: actions/configure-pages@v4
      - uses: actions/upload-pages-artifact@v3
        with:
          path: '.'
      - uses: actions/deploy-pages@v4
```

### 4. Verify Deployment

1. Visit your GitHub Pages URL
2. Check that `oauth-client-metadata.json` is accessible at the `client_id` URL
3. Try signing in with your Bluesky handle

## Deploying to Other Static Hosts

The same process works for any static hosting (Netlify, Vercel, Cloudflare Pages, etc.):

1. Update `oauth-client-metadata.json` with your domain
2. Update `src/app.js` with matching `clientMetadata`
3. Ensure `client_id` URL matches where `oauth-client-metadata.json` is hosted
4. Deploy all files including `lib/` directory

### Requirements

- **HTTPS required** - OAuth won't work over HTTP in production
- **client_id must be a URL** - Points to your `oauth-client-metadata.json`
- **redirect_uris must match** - Include all possible callback URLs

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
npm install
npm run build
```

## Troubleshooting

### "Invalid redirect URI"
- Ensure `redirect_uris` in both `oauth-client-metadata.json` and `src/app.js` include your exact callback URL
- Include trailing slashes consistently

### "client_id not found"
- Verify `oauth-client-metadata.json` is accessible at the `client_id` URL
- Check for CORS issues (GitHub Pages handles this automatically)

### OAuth works locally but not in production
- Make sure you switched from loopback mode (`clientMetadata: undefined`) to production config
- Verify all URLs use HTTPS

### "Missing required scope"
- In loopback mode, scopes are limited
- Some API calls (like `getProfile` through the agent) require production deployment with full scopes
- The example uses public API endpoints as a workaround

## License

MIT
