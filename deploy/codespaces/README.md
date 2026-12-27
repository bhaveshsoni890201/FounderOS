# FounderOS private development workspace

[Create a Codespace from the setup branch](https://codespaces.new/bhaveshsoni890201/FounderOS?ref=setup%2Fprivate-codespaces). Choose the FounderOS configuration. Use the smallest machine with enough available storage for the Docker builds. Usage counts towards your GitHub Codespaces quota. Reopen the same workspace from https://github.com/codespaces instead of creating duplicates.

The start command builds the actual hosted Go API, React web app and OptimalEngine, and starts PostgreSQL with pgvector, Redis and Caddy. GitHub handles HTTPS. Keep port 8787 private. Open it from Ports after setup reports Ready. Register your own account first. Do not share the URL before registration. Subsequent registrations require an invitation.

Run `bash deploy/codespaces/verify.sh` to check API health, sign-in mode and the login page’s CSS and JavaScript locally without creating an account. Open /login on the private URL to confirm the browser renders the form. Run `bash deploy/codespaces/start.sh` to retry. Inspect `/workspaces/.founderos-$CODESPACE_NAME/setup.log` privately. Never post server.env, credentials or unredacted logs. Provider credentials are optional. Add them only to the private server.env outside the checkout and rerun startup. No model access, paid calls, remote desktops, Content Lab service, native terminal or external backup is provisioned.

Use test data. Named Docker volumes are local to this environment. Stopping is different from deleting or rebuilding. Export important data before either deletion or rebuild. This is not always-on hosting. For a durable installation use [the VM guide](../../docs/founderos/HOSTING.md), separate storage, tested backups and the author's security checklist.
