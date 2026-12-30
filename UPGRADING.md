# Upgrading Huginn

This guide covers changes that may require configuration or data migration when upgrading an existing installation.  Dates refer to introduction on `master`, not necessarily a tagged release.  See [CHANGES.md](CHANGES.md) for the full change history and the [manual update guide](doc/manual/update.md) for the deployment procedure.

Before a database upgrade or column conversion, back up the database and plan a maintenance window with Huginn's web, scheduler, and worker processes stopped.  Keep the previous application version and a restorable database backup together.

## OpenAI image generation and transcription models

OpenAI retired `dall-e-2` and `dall-e-3` on May 12, 2026.  In an existing OpenAI Image Generation Agent that calls OpenAI, set `model` to `gpt-image-2.6-sunburst`, set `quality` to `auto` or leave it blank, and choose a size supported by that model.  Remove `style` and `response_format`, and describe the desired style in the prompt.  Update downstream Agents that read `image_url` to read `image_base64` instead.

Before February 26, 2027, switch OpenAI Speech Agents in `transcribe` mode from `whisper-1` to `gpt-transcribe` and set `response_format` to `json`.  The `language` option still accepts a single language hint.  Downstream Agents that use subtitle formats, timestamps, or `duration` need a separate migration.

OpenAI's `/v1/audio/translations` endpoint also shuts down on February 26, 2027.  The Speech Agent's `translate` mode still uses that endpoint.  OpenAI's replacement uses a [Realtime translation session](https://developers.openai.com/api/docs/guides/speech-to-text#translations).

## CSV Agent column selection

In `serialize` mode, CSV Agent uses the same columns for every row of JSON objects in a batch.  With `use_fields` unset, it includes every key found in the batch, in the order the keys first appear.  A key that occurs only in a later event now adds a column.  Missing values produce empty cells, including when `with_header` is `false`.

If a downstream consumer expects fixed columns across exports, set `use_fields` to a comma-separated list in the expected order, such as `name, email, phone`.  Consumers that read the header by name can accept varying columns if they can handle additional or missing columns between batches.

## Security upgrade for shared installations

The migration removes cross-user Agent links and Scenario memberships.  It clears missing or unauthorized OAuth Service bindings and disables the affected Agents.  After upgrading, reconnect those Agents to an authorized Service before enabling them again.

WebhookAgent no longer captures `Authorization`, `Cookie`, `Proxy-Authorization`, `Referer`, `X-Auth-Request-Access-Token`, `X-CSRF-Token`, or `X-Forwarded-Access-Token`.  Configure any authentication proxy to strip deployment-specific credential headers before forwarding webhook requests to Huginn.

If untrusted users could configure WebhookAgents on the instance, rotate `APP_SECRET_TOKEN` consistently across all Huginn processes to invalidate existing sessions.  Review existing webhook events for captured credentials and revoke or rotate any credentials you find.  Rotating `APP_SECRET_TOKEN` also invalidates existing signed file pointers.  Re-emit file pointers still needed by Agents that require signatures.

TwilioAgent rejects pending call URLs created with the previous tokens.  Send the events again if those calls still need to be delivered.

## JqAgent module loading

JqAgent filters can no longer load modules or read local JSON files using jq's module system.  Inline the required functions and pass data to the filter through the Agent's `variables` option or Event payloads.  If `USE_JQ` was enabled for untrusted users, rotate any secrets stored in JSON files readable by the Huginn process.

## Web responses from Agents owned by non-admin users

By default, only Agents owned by administrators can serve active content such as HTML, use the `Refresh` header, or redirect to another origin.  The policy applies to Agent web endpoints, including Webhook and Liquid Output Agents, and uses the Agent owner's role even for requests made without a login.

For a non-admin Agent, HTML and other unsupported content types are served as plain text.  JSON stays available, and RSS, Atom, and XML responses keep their media types and are served as attachments.  A redirect outside the instance's origin is rejected with HTTP 403.  A `Refresh` header from an Agent is dropped.

Review existing Agents that publish HTML or redirect to external sites.  On instances where everyone who can edit Agents is trusted to publish active content and redirect visitors from the Huginn domain, set `ALLOW_UNRESTRICTED_AGENT_WEB_RESPONSES=true` in the web process environment and restart it.  The default applies to the official containers and other installations.  No database migration is required.

## Google Calendar Publish Agent credentials

Google Calendar Publish Agents now require their own service account credentials.  Update any Agent that relied on credentials from the Huginn worker's environment.  If an Agent uses `google.key_file`, it also needs to migrate unless `ENABLE_INSECURE_AGENTS=true` is already set.  Agents with both `google.key` and `google.service_account_email` already configured can keep those settings.  This change requires no database migration.

For each Agent that needs to migrate:

1. Obtain the JSON key file for a Google service account with permission to create events on the target calendar.
2. In Huginn, open **Credentials** and save the value of `private_key` from the JSON key file as a credential named `google_calendar_key`.  If your Agents use different keys, give each credential a distinct name.
3. Edit the Agent and replace its `google` options with the settings below.  Replace the sample email with the `client_email` value from the same JSON key file.  Set the credential tag to the name you chose in step 2.  Keep the Agent's existing `calendar_id` and other top-level options.

   ```json
   {
     "google": {
       "key": "{% credential google_calendar_key %}",
       "service_account_email": "calendar@example.test"
     }
   }
   ```

4. After upgrading, send the Agent a test event.  Confirm it reports success and the event appears on the intended calendar.

## JqAgent environment isolation and outbound proxy enforcement

Introduced on `master` on 2026-11-09; included in v2026.11.09.

No database migration is required.  JqAgent now runs with an empty environment, and `OUTBOUND_PROXY` also covers HTTParty, open-uri and direct Net::HTTP requests.

If `USE_JQ` was enabled for untrusted users, rotate secrets supplied through Huginn's environment, including `APP_SECRET_TOKEN`.  Filters using `env` or `$ENV` now see an empty object; pass intended inputs through `variables`.

Use an `http://` proxy URL for compatibility with open-uri clients.  See [outbound request configuration](doc/manual/outbound-requests.md) if a request now fails under the proxy's destination policy.

## Moving Heroku deployments to heroku-24

Introduced on `master` on 2026-10-14; included in v2026.10.14.

Heroku deprecated the `heroku-22` stack and rejects builds on it from 2026-11.  New apps created from `app.json` or `bin/setup_heroku` now use `heroku-24` and Heroku's native multi-buildpack support instead of `heroku-buildpack-multi`.

Existing apps keep their stack and the `BUILDPACK_URL` setting when Huginn is updated, so move them yourself.  Set the new stack, replace `BUILDPACK_URL` with the buildpacks listed in `app.json`, and then deploy as described in the [Heroku update guide](doc/heroku/update.md):

```sh
heroku stack:set heroku-24
heroku config:unset BUILDPACK_URL
heroku buildpacks:clear
heroku buildpacks:add https://github.com/heroku/heroku-buildpack-apt.git
heroku buildpacks:add https://github.com/cantino/heroku-selectable-procfile.git
heroku buildpacks:add https://github.com/heroku/heroku-buildpack-nodejs.git
heroku buildpacks:add https://github.com/heroku/heroku-buildpack-ruby.git
```

The new stack and buildpacks take effect on the next deploy.

If you already use `heroku-24`, update the buildpack list as shown above before deploying.  Graphviz now comes from the APT buildpack; jq is included in the stack.

Dokku 0.38 and later also read the buildpacks listed in `app.json`.  If your Dokku app uses a Dockerfile, explicitly select the Dockerfile builder to prevent automatic selection of herokuish.  Replace `your-app` with your Dokku app name:

```sh
dokku builder:set your-app selected dockerfile
```

## Moving the PostgreSQL Compose example to PostgreSQL 18

Introduced on `master` on 2026-10-14; included in v2026.10.14.

The supplied `docker/single-process/postgresql.yml` pinned `postgres:9.5`, which reached end of life in 2021.  It now uses `postgres:18`.

This affects only installations started from that Compose file.  A separately managed PostgreSQL server is not touched by updating the Huginn image.  PostgreSQL does not upgrade a data directory in place across major versions: a `postgres:18` container refuses to start on a 9.5 data directory, so the data must be dumped with the old server and restored into the new one.  Until you do that, keep the `postgres` and `postgresdata` images at `postgres:9.5` in your copy of the file.

Follow the [dump and restore procedure](docker/single-process/README.md#upgrading-postgresql) in the single-process Docker guide, and keep the dump until Huginn has been verified against the new server.

## Stricter JSON parsing with json 3

Introduced on `master` on 2026-10-04; included in v2026.10.04.

The json 3 parser rejects duplicate object keys and JavaScript-style comments by default.  Agents reading such input may now fail; remove duplicate keys and comments at the source.

This applies regardless of `NATIVE_JSON_COLUMNS` or JSONPath mode.  No database migration is required for this update.

For custom Agents and additional gems, check the [json 3 API changes](https://github.com/ruby/json/blob/v3.0.2/CHANGES.md), including keyword options and removed methods.

## Gradual migration to RFC 9535 JSONPath

Introduced on `master` on 2026-09-21; included in v2026.09.22.

JSONPath was standardized in 2024 in [RFC 9535](https://www.rfc-editor.org/rfc/rfc9535.html).  Huginn now uses this standardized syntax and evaluation behavior by default.  Expressions require an explicit `$` root: for example, write `$.name` instead of `name`.  Legacy expressions may also differ in filter type conversion, existence tests, array selection, and method calls; adding `$` alone does not establish compatibility.

The normal `db:migrate` step converts simple expressions whose compatibility can be established conservatively.  When an Agent has an uncertain expression, the migration preserves its expressions and adds this option:

```json
{
  "use_legacy_jsonpath": true
}
```

This flag selects legacy validation and execution for that Agent.  Agents that migrate automatically do not receive the flag.  Explicit evaluator choices already saved on Agents are preserved.

Migration output lists URLs of Agents that retain legacy evaluation, grouped by user ID, without including expressions or event data.  Administrators can send each user their own list for review.  Set `DOMAIN` correctly so these links point to the instance.

For each listed Agent, rewrite its expressions for RFC 9535, remove `use_legacy_jsonpath` (or set it to `false`), and validate and test with representative input.  Check result values as well as syntax, particularly where legacy filters compare strings with numbers.  A WebsiteAgent using `on_change` may produce no events when its fetched results match existing events; an empty Dry Run result alone does not show that extraction failed.

To repeat the migration for Agents without an explicit evaluator choice:

```sh
RAILS_ENV=production bundle exec rake agents:migrate_jsonpaths
```

Legacy mode is a compatibility option, not an escape from the security restrictions.  Legacy method calls are limited to an allowlist, including calls in filters and computed indexes.  An expression using a disallowed method must be rewritten even if its Agent retains the legacy flag.

## Introducing delayed_job_master and avoiding stuck advisory locks

Introduced on `master` on 2026-09-14, alongside bounded Agent execution-lock waits and network timeouts.  Worker watchdog supervision followed on 2026-09-21.  Per-Agent execution serialization was introduced on 2026-08-25.

The default threaded runner remains available.  To isolate background jobs in separate, single-threaded worker processes, replace the threaded job process with separate scheduler and master processes, following [Procfile](Procfile):

```procfile
web: bundle exec puma -C config/puma.rb
jobs: bundle exec rails runner bin/agent_runner.rb
dj: env DELAYED_JOB_WORKERS=2 bundle exec bin/delayed_job_master -c config/delayed_job_master.rb
```

Apply this through your process manager and restart the deployment.  Stop the old `bin/threaded.rb` process when switching; the `jobs` process above retains scheduling, while `dj` handles queued jobs.  For Docker deployments, changing a source checkout's Procfile alone does not change the container's configured processes; configure the scheduler and master commands in your container orchestration.  Use Huginn's `bin/delayed_job_master` wrapper so the watchdog is loaded.

An Agent's advisory lock serializes its execution.  A stalled worker can hold that lock and block later runs.  Lock waits now time out, while the master watchdog monitors the full reservation, execution, and cleanup cycle independently of database responsiveness.  It first asks a timed-out worker to unwind, then forcibly terminates it after a grace period.  Closing the worker's database connection releases its session-held advisory locks; abandoned jobs follow the normal failure and retry policy.

Review these settings in [.env.example](.env.example) before switching:

| Setting | Default | Meaning |
| --- | --- | --- |
| `DELAYED_JOB_WORKERS` | `1` | Maximum worker processes; the example above uses two. |
| `DELAYED_JOB_MAX_MEMORY` | `512` | Worker recycling threshold in MB, checked after a job. |
| `DELAYED_JOB_MAX_RUNTIME` | `2` | Job runtime limit in minutes; master workers also apply it to the complete worker cycle. |
| `DELAYED_JOB_SHUTDOWN_GRACE` | `10` | Seconds to unwind before forced termination. |
| `AGENT_EXECUTION_LOCK_TIMEOUT` | `30` | Maximum Agent lock wait in seconds; zero means no wait. |
| `OUTBOUND_NETWORK_OPEN_TIMEOUT` | `10` | Outbound connection timeout in seconds. |
| `OUTBOUND_NETWORK_TIMEOUT` | `60` | Outbound request I/O timeout in seconds. |

Keep the lock wait well below the job runtime limit, noting their different units.  Increase the job limit for long shell commands, DelayAgent emit intervals, or batches whose total processing time exceeds two minutes.  Network timeouts are capped below the job runtime limit.  The master watchdog requires the master process setup; retaining the threaded runner does not enable process-level supervision.

After switching, check job failures and Agent logs for timeouts.  An administrator's "Run now" action resets failed-job state, but retry only after addressing the cause of the failure.

## Choosing outbound proxy routing

Forced routing and bundled Smokescreen were introduced on `master` on 2026-09-08.  Per-Agent opt-in routing followed on 2026-09-20.

Choose the mode appropriate to the instance:

| Mode | Official Docker images | Separately managed proxy | Agent configuration |
| --- | --- | --- | --- |
| Forced | `ENABLE_SMOKESCREEN=true` | Set `OUTBOUND_PROXY` to the proxy URL. | Applies regardless of `use_agent_proxy`; per-Agent `proxy` URLs are rejected. |
| Per-Agent | `START_SMOKESCREEN=true`; leave `ENABLE_SMOKESCREEN` and `OUTBOUND_PROXY` unset. | Set `AGENT_PROXY` to the proxy URL; leave `OUTBOUND_PROXY` unset. | Add `"use_agent_proxy": true` to supported Agents. |
| Unchanged routing | Leave both startup settings and both proxy URLs unset. | No new proxy configuration. | Omit `use_agent_proxy` or set it to `false`. |

The Docker startup settings start the bundled Smokescreen proxy on `http://127.0.0.1:4750`.  Forced mode defaults `OUTBOUND_PROXY` to that address; either startup setting defaults `AGENT_PROXY` to it.  Explicitly configured proxy URLs are preserved.  Apply the settings to all containers that make requests, including web and worker containers.

Forced routing is intended for instances where untrusted users can create Agents.  Per-Agent routing lets trusted users protect Agents that consume URLs from external events while retaining access to internal services elsewhere.  Setting `AGENT_PROXY` alone does not opt any Agent in.  `OUTBOUND_PROXY` always takes precedence, including when an Agent sets `use_agent_proxy` to `false`.

Existing `http_proxy` and related environment settings may still affect unchanged routing.  An opted-in Agent fails if no proxy is configured or the proxy is unavailable; it does not fall back to a direct connection.  Scenario imports use forced routing when configured, but do not opt in to `AGENT_PROXY`.

Smokescreen rejects internal destinations by default.  Review Agents that legitimately access internal services before enforcing it, and configure narrow exceptions as needed.  This routing does not cover non-HTTP protocols such as FTP, IMAP, or MQTT.  See [Restricting outbound requests](doc/manual/outbound-requests.md) for supported Agents, proxy exceptions, and coverage limits.

## Moving official images to MySQL 8

The amd64 multi-process image moved its bundled database to MySQL 8.0 on `master` on 2026-04-10.  Docker Compose database definitions moved to MySQL 8.0 on 2026-05-16.

The updated multi-process image and MySQL Compose definitions use MySQL 8.4 LTS.  The bundled server supports both amd64 and arm64.

This affects installations using the image's bundled database or the supplied MySQL Compose configuration.  Updating a Huginn application image does not upgrade a separately managed database server.  PostgreSQL installations do not need this migration.

### From MySQL 8.0 to 8.4

Back up the volume, retain the previous image, and run the [MySQL Upgrade Checker](https://dev.mysql.com/doc/mysql-shell/8.4/en/mysql-shell-utilities-upgrade.html) against the running 8.0 server before changing images.  MySQL 8.4 disables `mysql_native_password` by default.  Convert accounts used by Huginn or administrators to `caching_sha2_password` while 8.0 is still available.  The bundled database startup handles the local root account automatically; additional accounts need to be converted separately.

Stop Huginn's web, scheduler, and worker processes, set `innodb_fast_shutdown = 0`, and shut MySQL down cleanly.  Start MySQL 8.4 against the existing volume and allow the upgrade to complete before resuming Huginn.  Follow the commands for your deployment in the [single-process](docker/single-process/README.md#usage) or [multi-process](docker/multi-process/README.md#usage) Docker guide, or the [built-in database upgrade procedure](docker/multi-process/README.md#upgrading-the-built-in-database).

Keep the pre-upgrade backup until the new database and Huginn have been verified.  To roll back, restore that backup with the old database version rather than starting the old server against the upgraded volume.

### From MySQL 5.7

MySQL 5.7 cannot be upgraded directly to 8.4.  Back up the volume, stop Huginn's writers, set `innodb_fast_shutdown = 0` on the running 5.7 server, and shut it down cleanly.  Upgrade to MySQL 8.0 first.  For Compose, temporarily set both `mysql` and `mysqldata` images to `mysql:8.0` and let the server complete that upgrade.  Then follow the 8.0-to-8.4 procedure above, changing both images to `mysql:8.4`.

The new multi-process image refuses detected MySQL 5.7 data before starting the bundled server.  Use the previous Huginn image containing MySQL 8.0 for the intermediate upgrade.  That image's recovery helper downloads and verifies a MySQL 5.7 rescue binary and performs a clean shutdown before starting 8.0.  This recovery step requires amd64 and access to the download server; it is not available on arm64 and is not a general migration path for MariaDB or arbitrary older versions.

## Opting in to native JSON columns

Introduced on `master` on 2026-04-13.  MySQL sort-buffer guidance and the bundled server setting were added on 2026-07-29.

This migration is optional and independent of the JSONPath evaluator change.  Leaving `NATIVE_JSON_COLUMNS` unset retains serialized text columns.  Opting in converts Agent options and memory, Event payloads, and Service options to MySQL `JSON` or PostgreSQL `JSONB`.

Before conversion, back up the database, stop Huginn processes, and allow time for table alterations, especially for a large Events table.  For MySQL, configure `sort_buffer_size` to at least `4M` to avoid "Out of sort memory" errors when sorting rows containing JSON columns:

```ini
[mysqld]
sort_buffer_size = 4M
```

The bundled MySQL server already includes this setting.  For an external server, apply it through that server's configuration; see the [installation guide](doc/manual/installation.md).

Run migrations with the opt-in variable present:

```sh
RAILS_ENV=production NATIVE_JSON_COLUMNS=true bundle exec rake db:migrate
```

For Docker-managed migrations, pass `NATIVE_JSON_COLUMNS=true` to the container running the migrations.  The optional migration path is enabled by any nonempty value, so leave the variable unset to opt out; do not use `NATIVE_JSON_COLUMNS=false`.

The flag controls migration discovery, not runtime serialization.  You can enable it later even if ordinary migrations are already up to date, and remove it after conversion completes.  Removing it does not convert columns back to text.  Restart Huginn processes after conversion so they reload the column types.  If conversion fails, inspect the migration error and database state before resuming; do not assume all column changes were rolled back.
