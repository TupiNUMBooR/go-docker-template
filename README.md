<!-- README.md -->

# go-docker-template

![](docs/banner.avif)

Minimal Docker-ready Go project template with repository configuration, license, a Hello World HTTP server, and tests. A clean starting point for new projects with no external dependencies.

![Latest Release](https://img.shields.io/github/v/release/tupinumboor/go-docker-template)
![Release Date](https://img.shields.io/github/release-date/tupinumboor/go-docker-template)
![Build](https://img.shields.io/github/actions/workflow/status/tupinumboor/go-docker-template/release.yml?label=build&logo=githubactions)

![Top Lang](https://img.shields.io/github/languages/top/tupinumboor/go-docker-template?logo=go)
![License](https://img.shields.io/github/license/tupinumboor/go-docker-template)

[GitHub](https://github.com/tupinumboor/go-docker-template)

## Run

Optionally create `.env` to configure the application:

```dotenv
CHAOS_LEVEL=42
```

Build and run:

```bash
tools/run.sh
```

Once the service is running, send a request from another terminal:

```bash
curl http://localhost:17071
```

## Release

Create and push a version tag to trigger the release workflow:

```bash
git tag v1.0.0
git push origin v1.0.0
```

## Deploy

Configure the remote server in `.env`:

```dotenv
SSH_ADDRESS=user@server
REMOTE_DIR=/opt/go-docker-template
```

Optionally configure the remote application in `deploy/.env`:

```dotenv
CHAOS_LEVEL=42
```

Deploy and start the services:

```bash
tools/server-deploy.sh
```

Open a remote shell or SFTP session:

```bash
tools/server-ssh.sh
tools/server-sftp.sh
```
