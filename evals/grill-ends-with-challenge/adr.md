# Secrets live in the vault file

Credentials are read from `config/secrets.toml`, which the deploy mounts, and never from environment variables.

## Why

Environment variables leak into process listings and crash dumps.
