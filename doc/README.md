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

## Try a Scenario

Download [Watch US job postings](agents/us-job-feed.json) and upload it under
**Scenarios → Import Scenario**. The Website Agent starts disabled. Review
the title filter in its URL, then enable it to check a public JSON feed once
a day. Each match creates an Event with a title, employer and original link.
Run it again with the same results to see how `on_change` skips duplicates.
