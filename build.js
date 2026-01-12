import * as esbuild from 'esbuild'

const commonOptions = {
  bundle: true,
  format: 'esm',
  platform: 'browser',
  target: 'es2020',
  minify: false,
  sourcemap: true,
  mainFields: ['browser', 'module', 'main'],
}

// Bundle @atproto/oauth-client-browser
await esbuild.build({
  ...commonOptions,
  entryPoints: ['src/oauth-client-browser.js'],
  outfile: 'lib/oauth-client-browser.js',
})

// Bundle @atproto/api
await esbuild.build({
  ...commonOptions,
  entryPoints: ['src/api.js'],
  outfile: 'lib/api.js',
})

console.log('Build complete! Libraries in lib/')
