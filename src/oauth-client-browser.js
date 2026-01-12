// Explicit re-exports for ESM compatibility
import pkg from '@atproto/oauth-client-browser'

export const {
  BrowserOAuthClient,
  LoginContinuedInParentWindowError,
  buildLoopbackClientId,
  OAuthClient,
  OAuthSession,
  OAuthCallbackError,
  OAuthResponseError,
  TokenRefreshError,
  TokenRevokedError,
  TokenInvalidError,
} = pkg

export default pkg
