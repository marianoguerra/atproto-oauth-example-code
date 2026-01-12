// Explicit re-exports for ESM compatibility
import pkg from '@atproto/api'

export const {
  Agent,
  AtpAgent,
  BskyAgent,
  CredentialSession,
  AtUri,
  BlobRef,
  RichText,
  AppBskyFeedDefs,
  AppBskyActorDefs,
} = pkg

export default pkg
