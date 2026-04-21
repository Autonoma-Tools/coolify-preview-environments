# Coolify Preview Environments: How to Set Up Per-PR Deploys on Your Own Server

Companion code for the Autonoma blog post 'Coolify Preview Environments: How to Set Up Per-PR Deploys on Your Own Server.' Contains the GitHub Actions workflows for creating and tearing down Coolify preview applications, a Docker Compose example for preview deployments, and the Autonoma trigger script for wiring E2E tests into every PR preview URL.

> Companion code for the Autonoma blog post: **[Coolify Preview Environments: How to Set Up Per-PR Deploys on Your Own Server](https://getautonoma.com/blog/coolify-preview-environments)**

## Requirements

A running Coolify instance with a public IP, a GitHub repository connected to Coolify, a domain with a wildcard DNS A record (*.preview.yourdomain.com) pointing to the Coolify server, wildcard Let's Encrypt SSL configured in Coolify's Traefik settings, and an Autonoma account with an API key for E2E test triggering.

## Quickstart

```bash
git clone https://github.com/Autonoma-Tools/coolify-preview-environments.git
cd coolify-preview-environments
Clone the repo, add your COOLIFY_API_TOKEN, COOLIFY_BASE_URL, and AUTONOMA_API_KEY as GitHub Actions repository secrets, update the fqdn pattern in coolify-preview.yml to match your wildcard DNS subdomain, copy docker-compose.preview.yml into your project root, and open a pull request to see a preview environment spin up automatically.
```

## Project structure

```
.
├── .github/
│   └── workflows/
│       ├── coolify-preview.yml
│       └── coolify-teardown.yml
├── examples/
│   ├── create-coolify-preview.sh
│   └── trigger-autonoma-local.sh
├── scripts/
│   └── trigger-autonoma.sh
├── docker-compose.preview.yml
├── .gitignore
├── LICENSE
└── README.md
```

- `.github/workflows/` — GitHub Actions workflows that create and tear down Coolify preview applications per pull request.
- `scripts/` — Shell scripts invoked by the workflows (e.g. Autonoma E2E trigger).
- `examples/` — Runnable examples you can execute locally against your own Coolify server.
- `docker-compose.preview.yml` — Minimal Compose definition Coolify uses to build each preview service.

## About

This repository is maintained by [Autonoma](https://getautonoma.com) as reference material for the linked blog post. Autonoma builds autonomous AI agents that plan, execute, and maintain end-to-end tests directly from your codebase.

If something here is wrong, out of date, or unclear, please [open an issue](https://github.com/Autonoma-Tools/coolify-preview-environments/issues/new).

## License

Released under the [MIT License](./LICENSE) © 2026 Autonoma Labs.
