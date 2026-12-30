# Documentation

## Installation and upgrading

### Docker (recommended)

- [Run Huginn with Docker](docker/install.md) Try Huginn in one container, or run it in production with Docker Compose

### Dokku

- [Deploy with Dokku](docker/install.md#deploying-with-dokku) Use the recommended official Docker image with separate web and worker processes

### Manual installation

Step-by-step instructions to install Huginn from source on a Debian or Ubuntu server.  This guide is maintained on a best-effort basis; Docker is recommended.

- [Install](manual/README.md) Requirements, directory structures and installation from source.
- [Update](manual/update.md) Update your installation.
- Deploy updates via [Capistrano](manual/capistrano.md).
- [Optional configuration](manual/configuration.md) Outbound request restrictions, WeatherAgent API key, running without SSL, private development

### Heroku

- [Deploy to Heroku](heroku/install.md)
- [Update](heroku/update.md) an existing Heroku deployment

### Hosting providers

- [Sponsored hosting providers](sponsors.md) Managed Huginn hosting offered by sponsors, and the listing policy

## Website Agent examples

- [Keep each OPML feed with its category](agents/opml.md)
