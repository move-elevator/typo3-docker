<div align="center">

# typo3-docker

[![CGL](https://img.shields.io/github/actions/workflow/status/move-elevator/typo3-docker/build-and-publish-deployment.yaml?label=build&logo=github)](https://github.com/move-elevator/typo3-docker/actions/workflows/build-and-publish-deployment.yaml)
[![License](https://img.shields.io/github/license/move-elevator/typo3-docker)](LICENSE)

</div>

This repository provides docker images in [move:elevator](https://www.move-elevator.de/) TYPO3 projects. It is not meant to be used anywhere else.

All images are built from one [Dockerfile](Dockerfile). The PHP and Node versions are build arguments, the flavour is the build target:

| Image | PHP | Node | Target |
|-------|-----|------|--------|
| `php8.3-composer-node26-slim` | 8.3 | 26 | `slim-node` |
| `php8.4-composer` | 8.4 | – | `full` |
| `php8.4-composer-slim` | 8.4 | – | `slim` |
| `php8.5-composer` | 8.5 | – | `full` |
| `php8.5-composer-slim` | 8.5 | – | `slim` |
| `php8.5-composer-node24` | 8.5 | 24 | `full-node` |
| `php8.5-composer-node24-slim` | 8.5 | 24 | `slim-node` |
| `php8.5-composer-node26-slim` | 8.5 | 26 | `slim-node` |
| `php8.6-composer-slim` | 8.6 | – | `slim` |
| `php8.6-composer-node26-slim` | 8.6 | 26 | `slim-node` |

The `slim` variants omit `python3-pip` and the legacy `db-sync-tool`/`file-sync-tool` Python packages. Use them once your project has migrated to [`konradmichalik/php-sync-tool`](https://github.com/konradmichalik/php-sync-tool).

Composer is the latest 2.x release at build time. Images are rebuilt monthly; a failed build opens an issue, because the previous image (and its Composer) stays published until a build succeeds.

### Adding a variant

Add one line to the matrix in the [workflow](.github/workflows/build-and-publish-deployment.yaml), no new Dockerfile needed:

```yaml
- { image: php8.6-composer-node28-slim, php: "8.6", node: "28", target: slim-node }
```

To try it locally:

```bash
docker build --build-arg PHP_VERSION=8.6 --build-arg NODE_VERSION=26 --target slim-node -t php8.6-composer-node26-slim .
```

## ⚡ Usage

Use the desired image in your `docker-compose.yml` file or `.gitlab-ci.yml` file:

```yaml
image: ghcr.io/move-elevator/php8.5-composer-slim:latest
```

## ⭐ License

This project is licensed under [GNU General Public License 3.0 (or later)](LICENSE).