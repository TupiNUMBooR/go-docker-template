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

## Run locally

Set `CHAOS_LEVEL` in `.env` to customize the response. Use `USER_ID` and `GROUP_ID` to override `0:0`.

```bash
tools/run.sh
```

Check the server from another terminal.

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

You can set `CHAOS_LEVEL`, `USER_ID`, and `GROUP_ID` in `deploy/.env`.

Deploy and start the services:

```bash
tools/server-deploy.sh
```

Open a remote shell or SFTP session:

```bash
tools/server-ssh.sh
tools/server-sftp.sh
```
