# FounderOS browser demo

[Open the public demo](https://founderos-bhavesh.vercel.app)

This is the fork's React web app with an in-browser adapter for its end-to-end test fixtures. Home, Agents, Funnel, Memory, Content Lab, Studio and Usage have sample data. Service status, accounts and approvals are simulated. Never use real credentials or personal data. Refresh resets the in-memory API. UI preferences can remain in browser storage.

This build does not run Go, Redis, PostgreSQL, OptimalEngine, native shells, external delivery, purchases or remote computers. Some actions, downloads and live streams are unavailable. See [full installation](../../docs/founderos/SETUP.md) for the desktop stack.

## Rebuild

Use this directory as an isolated Vercel project root, framework Other, install command `echo Preparing`, build command `bash build.sh`, output `dist`. No secrets required. On Linux use a clean copy of this directory with Node 26, npm, curl, GNU tar and sed. Run `bash build.sh` from this directory. Each run uses a temporary checkout and replaces the generated dist directory after validation. The script downloads the pinned public fork revision, installs the web lockfile, bundles sample data and runs API checks before Vite. Only dist is served. Changes are confined to the extracted build copy.

The deployment is manual. For updates, change the pinned commit after reviewing the new fixtures and dependencies, redeploy, and verify /home, /agents, /brain, /funnel and /usage. Keep this separate from any real operator server.
