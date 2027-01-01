# Changes

| Date       | Changes                                                                                                      |
|------------|--------------------------------------------------------------------------------------------------------------|
| 2027-01-01 | Update Ruby and npm dependencies.  Rubyzip 3.10.1 fixes four security advisories, and PDF Reader 2.18.0 adds stricter input checks. [#3910](https://github.com/huginn/huginn/pull/3910) |
| 2027-01-01 | Keep processing the rest of a TumblrPublishAgent batch when a post fails. [#3906](https://github.com/huginn/huginn/pull/3906) |
| 2027-01-01 | Trim DeDuplicationAgent memory before checking for duplicates when its lookback is lowered. [#3903](https://github.com/huginn/huginn/pull/3903) |
| 2027-01-01 | Return `0.0` for a change from zero to zero and `null` for a change from zero to a nonzero value in AttributeDifferenceAgent's `percentage_change` mode. [#3898](https://github.com/huginn/huginn/pull/3898) |
| 2027-01-01 | Correct the CommanderAgent disable example and show how to set actions per target. [#3904](https://github.com/huginn/huginn/pull/3904) |
| 2027-01-01 | Clarify that `AGENT_LOG_LENGTH` is applied when a new Agent log entry is saved. [#3905](https://github.com/huginn/huginn/pull/3905) |
| 2026-12-31 | Default to GPT Image 2.6 Sunburst for OpenAI image generation and GPT-Transcribe for file transcription.  GPT Image emits `image_base64`.  See the [upgrade notes](UPGRADING.md#openai-image-generation-and-transcription-models) for Agents using DALL-E or Whisper. [#3866](https://github.com/huginn/huginn/issues/3866) |
| 2026-12-31 | Apply UserLocationAgent's accuracy and distance filters to webhook locations and calculate distance from the full coordinates.  Existing configured limits can now cause webhook locations to be dropped. [#3897](https://github.com/huginn/huginn/pull/3897) |
| 2026-12-31 | Provide a complete JSON options example for finding new lowest prices with ChangeDetectorAgent. [#3896](https://github.com/huginn/huginn/pull/3896) |
| 2026-12-31 | Preserve PeakDetectorAgent history for numeric groups when Agent memory is saved and reloaded. [#3895](https://github.com/huginn/huginn/pull/3895) |
| 2026-12-30 | Support numbers and booleans in TriggerAgent equality, membership, and regular expression rules.  Existing rules that use these values may match differently after upgrading. [#3894](https://github.com/huginn/huginn/pull/3894) |
| 2026-12-30 | Translate the Events list through Rails I18n, including headings, column labels, and action prompts. [#3892](https://github.com/huginn/huginn/pull/3892) |
| 2026-12-30 | Remove the npm build cache from both production Docker images. [#3893](https://github.com/huginn/huginn/pull/3893) |
| 2026-12-26 | Include `[info]` or `[error]` in Agent log lines written to standard output.  If your log parser matches `Agent#123:`, update it to handle `Agent#123 [info]:` and `Agent#123 [error]:`. [#3879](https://github.com/huginn/huginn/pull/3879) |
| 2026-12-26 | Make SlackAgent's `channel` optional.  Leave it blank to use the webhook's configured channel. [#3887](https://github.com/huginn/huginn/pull/3887) |
| 2026-12-26 | Keep CSV Agent values under the correct columns when events have missing fields or list fields in a different order.  Without `use_fields`, include every field in the batch.  See the [upgrade notes](UPGRADING.md#csv-agent-column-selection) for fixed-column exports. [#3889](https://github.com/huginn/huginn/pull/3889) |
| 2026-12-26 | Apply a 64 MiB soft memory limit to JavaScriptAgent runs and a five-second timeout per JavaScript evaluation during dry runs.  Thanks to [@yalinGenc704](https://github.com/yalinGenc704) for reporting the dry-run issue. |
| 2026-12-26 | Return HTTP 503 from Agent web endpoints when the Agent is busy, so requests can be retried. [GHSA-cvgf-7q9m-9gxm](https://github.com/huginn/huginn/security/advisories/GHSA-cvgf-7q9m-9gxm) |
| 2026-12-26 | Keep Node.js and compilers in the Docker build stages and ship precompiled assets and both MySQL and PostgreSQL adapters in the runtime images.  On arm64, the single-process image is about 31% smaller and the multi-process image about 20% smaller than the previous GHCR images. [#3891](https://github.com/huginn/huginn/pull/3891) |
| 2026-12-26 | Pin Docker build inputs and publish SBOMs and build provenance for amd64 and arm64.  Sign the image digests with GitHub artifact attestations and verify and test the images by digest before applying release tags. [#3891](https://github.com/huginn/huginn/pull/3891) |
| 2026-12-26 | Add a web health check to the multi-process Docker image and update the Docker usage examples to use user-defined networks. [#3868](https://github.com/huginn/huginn/pull/3868) [#3869](https://github.com/huginn/huginn/pull/3869) |
| 2026-12-26 | Clarify the [trust model](SECURITY.md#trust-model).  Share a Huginn instance only with trusted users.  A stock installation has no per-user limits on Agent counts or scheduling frequency. |
| 2026-12-25 | Update Nokogiri to 1.19.8, Puma to 8.2.1, pdf-reader to 2.17.0, Bootsnap to 1.27.1, RDoc to 8.2.0, and rubyzip to 3.9.0 for security fixes.  Update JSON to 3.3.2, JWT to 3.5.0, Net::HTTP to 0.11.1, REXML to 3.5.2, and URI to 1.1.4 for more robust input handling and validation. |
| 2026-12-25 | Reject Agent saves when Liquid interrupts validation, and remove cross-user Agent links and Scenario memberships during migration.  Thanks to [@yalinGenc704](https://github.com/yalinGenc704) and [@YusefSyed](https://github.com/YusefSyed) for the reports. [GHSA-9x8w-m65m-wjr7](https://github.com/huginn/huginn/security/advisories/GHSA-9x8w-m65m-wjr7) |
| 2026-12-25 | Reject missing or unauthorized OAuth Service bindings and check Service access when Agents use them.  The migration disables Agents with invalid bindings.  Thanks to [@yalinGenc704](https://github.com/yalinGenc704) for the report. [GHSA-xhjh-ggjr-qj4w](https://github.com/huginn/huginn/security/advisories/GHSA-xhjh-ggjr-qj4w) |
| 2026-12-25 | Exclude cookies, authentication headers, referrers, and CSRF tokens from WebhookAgent event headers.  See the [upgrade notes](UPGRADING.md#security-upgrade-for-shared-installations) to invalidate previously captured sessions.  Thanks to [@yalinGenc704](https://github.com/yalinGenc704) for the report. [GHSA-4p82-qhhj-6f7p](https://github.com/huginn/huginn/security/advisories/GHSA-4p82-qhhj-6f7p) |
| 2026-12-25 | Limit Agent HTTP requests and redirects to HTTP and HTTPS destinations.  Thanks to [@yalinGenc704](https://github.com/yalinGenc704) for the report. [GHSA-jj7x-xggp-mh55](https://github.com/huginn/huginn/security/advisories/GHSA-jj7x-xggp-mh55) |
| 2026-12-25 | Strengthen TwilioAgent call callback tokens and invalidate pending call URLs created before this upgrade.  Thanks to [@yalinGenc704](https://github.com/yalinGenc704) for the report. [GHSA-hc35-rv92-22hm](https://github.com/huginn/huginn/security/advisories/GHSA-hc35-rv92-22hm) |
| 2026-12-25 | Keep shared Scenario descriptions from activating HTML help popovers.  Thanks to [@yalinGenc704](https://github.com/yalinGenc704) for the report. [GHSA-8j9x-gppp-695h](https://github.com/huginn/huginn/security/advisories/GHSA-8j9x-gppp-695h) |
| 2026-12-21 | Update Ruby and npm dependencies.  Feedjira 4.1.0 exposes YouTube video thumbnails in RssAgent's `image` field. [#3884](https://github.com/huginn/huginn/pull/3884) |
| 2026-12-21 | Update Crass to 1.0.10 for CSS sanitization security. [#3886](https://github.com/huginn/huginn/pull/3886) |
| 2026-12-21 | Prevent JqAgent filters from loading local jq modules and JSON files.  Thanks to [@itaya12](https://github.com/itaya12) for the report.  See the [upgrade notes](UPGRADING.md#jqagent-module-loading). [GHSA-hvr4-hrrg-9g8x](https://github.com/huginn/huginn/security/advisories/GHSA-hvr4-hrrg-9g8x) |
| 2026-12-21 | Skip filesystem checks when validating a ShellCommandAgent if insecure Agents are disabled.  Thanks to [@web-hacker-team](https://github.com/web-hacker-team) for the report. [GHSA-9jvh-68wq-3457](https://github.com/huginn/huginn/security/advisories/GHSA-9jvh-68wq-3457) |
| 2026-12-21 | Apply the configured `AGENT_PROXY` to the Liquid `uri_expand` filter when an Agent opts in.  Thanks to [@NixAudits](https://github.com/NixAudits) for the report. [GHSA-42g2-8wr5-874m](https://github.com/huginn/huginn/security/advisories/GHSA-42g2-8wr5-874m) |
| 2026-12-21 | Validate Agent association ownership before interpolating options, and restrict Liquid access to related Agents and key-value stores to the same user.  Thanks to [@oz9un](https://github.com/oz9un) and [@NixAudits](https://github.com/NixAudits) for the reports. [GHSA-9h49-qjrh-373h](https://github.com/huginn/huginn/security/advisories/GHSA-9h49-qjrh-373h) |
| 2026-12-13 | Raise the minimum versions of aws-sdk-s3, mini_magick, omniauth-rails_csrf_protection, and pg. [#3873](https://github.com/huginn/huginn/pull/3873) |
| 2026-11-30 | Strip `Set-Cookie` from restricted Agent responses.  Start OAuth connections and reauthorize existing services from the Services page.  Direct GET links to provider authorization endpoints now return 404. |
| 2026-11-30 | Update HTTParty to 0.25.1 and Puma to 8.1.3 for security fixes.  HTTParty restricts forwarding credentials and cookies on cross-origin redirects. [#3862](https://github.com/huginn/huginn/pull/3862) [#3863](https://github.com/huginn/huginn/pull/3863) |
| 2026-11-30 | Click the URL in a WebhookAgent summary to copy it without sending a request to the endpoint. |
| 2026-11-30 | Preserve long runs of punctuation when TelegramAgent splits text or media captions.  The private chat instructions now identify which bot to start. [#3850](https://github.com/huginn/huginn/pull/3850) [#3851](https://github.com/huginn/huginn/pull/3851) |
| 2026-11-30 | Follow HTTP 308 redirects in the Liquid `uri_expand` filter. [#3859](https://github.com/huginn/huginn/pull/3859) |
| 2026-11-30 | Load UI translations from gems listed in `ADDITIONAL_GEMS`.  See [Translation gems](README.md#translation-gems) for setup. [#3858](https://github.com/huginn/huginn/pull/3858) |
| 2026-11-27 | Apply `OUTBOUND_PROXY` to SlackAgent webhook requests so they pass through the configured egress proxy. |
| 2026-11-19 | Upgrade to Ruby 4.0.10 for security fixes in Regexp and String case conversion. [Ruby release notes](https://www.ruby-lang.org/en/news/2026/11/18/ruby-4-0-10-released/) |
| 2026-11-18 | Restrict active content and cross-origin redirects from Agent web responses to administrator-owned Agents by default.  See the [upgrade guide](UPGRADING.md#web-responses-from-agents-owned-by-non-admin-users) for compatibility settings. |
| 2026-11-18 | Restrict the shared `OPENAI_API_KEY` to the origin configured by `OPENAI_BASE_URL`, which defaults to the OpenAI API.  Set an Agent-specific `api_key` for other origins that require authentication. |
| 2026-11-18 | Require explicit service account credentials for Google Calendar Publish Agents.  Server-side key files require `ENABLE_INSECURE_AGENTS=true`.  See the [upgrade guide](UPGRADING.md#google-calendar-publish-agent-credentials) for migration steps. |
| 2026-11-09 | Prevent JqAgent filters from reading the server environment, and enforce `OUTBOUND_PROXY` for HTTParty, open-uri and direct Net::HTTP requests.  Thanks to [@akash111-hue](https://github.com/akash111-hue) for reporting both issues.  See the [upgrade notes](UPGRADING.md#jqagent-environment-isolation-and-outbound-proxy-enforcement) for secret rotation and proxy compatibility guidance. |
| 2026-11-05 | Fix stored XSS in shared OAuth service names and Agent descriptions, and require POST with CSRF protection for user switching.  Thanks to [@leediay153](https://github.com/leediay153) for reporting the service-name issue. [GHSA-rjw9-xx87-f2ww](https://github.com/huginn/huginn/security/advisories/GHSA-rjw9-xx87-f2ww) |
| 2026-10-26 | Require the eMudhra CA distrust update in Docker images and prefer the OS CA store for gRPC connections. |
| 2026-10-26 | Use Active Record validation for service-name sort directions. [#3759](https://github.com/huginn/huginn/pull/3759) |
| 2026-10-26 | Add responsive scenario and service filters to the Agents page, including agents without a scenario. [#3776](https://github.com/huginn/huginn/pull/3776) |
| 2026-10-26 | Pass through events when DeDuplicationAgent's configured property renders to an empty string, without remembering them as duplicates. [#3793](https://github.com/huginn/huginn/pull/3793) |
| 2026-10-26 | Interpolate Basic Authentication values during web request validation. [#3769](https://github.com/huginn/huginn/pull/3769) |
| 2026-10-26 | Link the failed-jobs toolbar icon to the last jobs page, enlarge the New Agent type list, and enable Graphviz rendering by default. [#3775](https://github.com/huginn/huginn/pull/3775) [#3772](https://github.com/huginn/huginn/pull/3772) [#3771](https://github.com/huginn/huginn/pull/3771) |
| 2026-10-26 | Fix buildpack selection and Graphviz installation on Heroku, and document Docker-based Dokku deployment. |
| 2026-10-24 | Upgrade Ruby to 4.0.9 and the bundled MySQL server to 8.4.13. [#3805](https://github.com/huginn/huginn/pull/3805) [#3809](https://github.com/huginn/huginn/pull/3809) |
| 2026-10-24 | Select the web interface language with `LOCALE`, using translations from an additional gem and falling back to English for missing translations. [#3781](https://github.com/huginn/huginn/pull/3781) |
| 2026-10-24 | Update Docker `latest` tags only when a release passes the Docker specs.  Use the `master` image tag for builds from the development branch. [#3802](https://github.com/huginn/huginn/pull/3802) |
| 2026-10-24 | Refresh Smokescreen, Ruby gems, and npm dependencies. |
| 2026-10-14 | Show maps of location Events with OpenStreetMap and Leaflet when UserLocationAgent has no Google Maps `api_key`, instead of showing no map. [#3791](https://github.com/huginn/huginn/pull/3791) |
| 2026-10-14 | Upgrade the PostgreSQL Docker Compose example from PostgreSQL 9.5 to 18.  See the [upgrade guide](UPGRADING.md#moving-the-postgresql-compose-example-to-postgresql-18) before using it with an existing database. [#3789](https://github.com/huginn/huginn/pull/3789) |
| 2026-10-14 | Move the Heroku setup to the `heroku-24` stack and Heroku's native multi-buildpack support.  Existing apps must be moved by hand; see the [upgrade guide](UPGRADING.md#moving-heroku-deployments-to-heroku-24). [#3788](https://github.com/huginn/huginn/pull/3788) |
| 2026-10-14 | Remove the OpenShift and Cloud Foundry deployment files, whose platforms are no longer available. [#3788](https://github.com/huginn/huginn/pull/3788) |
| 2026-10-14 | Rewrite the README and deployment documentation around Docker, and add a [security policy](SECURITY.md), a [contributing guide](CONTRIBUTING.md), and a [sponsors page](doc/sponsors.md). [#3788](https://github.com/huginn/huginn/pull/3788) |
| 2026-10-11 | Stop the bundled MySQL server in the multi-process image together with its child processes, so that leftover socket locks no longer prevent the next start. |
| 2026-10-11 | Run the Docker specs against a release's images before tagging them with the release version. |
| 2026-10-04 | Upgrade to json 3.0.2, which rejects duplicate object keys and JavaScript-style comments by default.  See the [upgrade guide](UPGRADING.md#stricter-json-parsing-with-json-3) for input and custom Agent compatibility notes. |
| 2026-10-04 | Translate navigation labels through locale keys while preserving the existing English text. [#3763](https://github.com/huginn/huginn/pull/3763) |
| 2026-10-04 | Deduplicate automatic Agent checks from schedules and controller Agents while a check is queued, running, or awaiting retry. [#3767](https://github.com/huginn/huginn/pull/3767) |
| 2026-09-24 | Upgrade the bundled database and Docker Compose MySQL services to MySQL 8.4 LTS, with bundled server support on amd64 and arm64.  See the [upgrade guide](UPGRADING.md#moving-official-images-to-mysql-8) before upgrading an existing database. [#3757](https://github.com/huginn/huginn/pull/3757) |
| 2026-09-22 | Restrict legacy JSONPath method calls to an allowlist, including calls in filters and computed indexes.  Calls outside the allowlist are blocked even when legacy evaluation is enabled. [GHSA-9x7r-mpvj-vj8v](https://github.com/huginn/huginn/security/advisories/GHSA-9x7r-mpvj-vj8v) |
| 2026-09-22 | Use RFC 9535 JSONPath evaluation by default, requiring an explicit `$` root.  Support gradual migration with a per-Agent legacy compatibility flag.  See the [upgrade guide](UPGRADING.md#gradual-migration-to-rfc-9535-jsonpath) for migration details. |
| 2026-09-21 | Supervise stalled `delayed_job_master` workers with a watchdog.  Timed-out workers are asked to unwind, then forcibly terminated after a grace period; abandoned jobs follow the usual failure and retry policy.  Reset failed-job state when an administrator selects "Run now". [#3755](https://github.com/huginn/huginn/pull/3755) |
| 2026-09-20 | Add opt-in proxy routing so trusted users can guard against unintended internal-resource access from event-derived URLs.  Set `AGENT_PROXY` and the `use_agent_proxy` option to let individual Agents opt in, including JavaScriptAgent's `Agent.fetch` and `Agent.fetchAll`.  The official Docker images also support `START_SMOKESCREEN=true` to start the bundled proxy without forcing its use.  Existing `ENABLE_SMOKESCREEN` and `OUTBOUND_PROXY` enforcement is unchanged.  See [doc/manual/outbound-requests.md](doc/manual/outbound-requests.md). |
| 2026-09-20 | Fix FtpsiteAgent checks failing on Ruby 4 when FTP timeout options were mistaken for the host.  Preserve the original error if FTP initialization fails. |
| 2026-09-20 | Upgrade Ruby to 4.0.7 and the Docker images to Ubuntu Noble, fixing a `mini_racer` load error during asset precompilation. [#3753](https://github.com/huginn/huginn/pull/3753) |
| 2026-09-16 | Make the single-process Docker worker container wait for pending migrations, fixing `undefined method 'uniqueness_key='` in workers that started before the web container had migrated. [#3746](https://github.com/huginn/huginn/issues/3746) |
| 2026-09-14 | Bound Agent execution-lock waits and outbound network connection and I/O waits with configurable timeouts. [#3745](https://github.com/huginn/huginn/pull/3745) |
| 2026-09-14 | Add an opt-in `delayed_job_master` process with single-threaded workers, configurable concurrency, and memory-based recycling.  The existing threaded runner remains the default. [#3744](https://github.com/huginn/huginn/pull/3744) |
| 2026-09-08 | Bundle [Smokescreen](https://github.com/stripe/smokescreen) in the Docker images.  Set `ENABLE_SMOKESCREEN=true` to route all outbound HTTP(S) requests through it and keep Agents from reaching private or link-local addresses.  See [doc/manual/outbound-requests.md](doc/manual/outbound-requests.md). |
| 2026-09-08 | Add `OUTBOUND_PROXY` to route all outbound HTTP(S) requests, including Scenario imports, through an egress proxy and refuse per-Agent proxies, so that a proxy such as Smokescreen can keep Agents from reaching internal addresses on shared instances.  Agents without a `proxy` option now honor `http_proxy` on the `net_http` backend. |
| 2026-09-08 | Give Scenario imports by URL a timeout and a size limit, follow redirects, and report any fetch failure as a validation error instead of a server error. |
| 2026-09-07 | Retire TwitterStreamAgent, which has not been able to work since Twitter retired the v1.1 streaming API in 2023.  Existing Agents remain loadable but new ones cannot be created. |
| 2026-09-07 | Sanitize Markdown in Scenario descriptions and validate Scenario icons, fixing a cross-user XSS via Scenario import. [GHSA-x738-j22q-h2jw](https://github.com/huginn/huginn/security/advisories/GHSA-x738-j22q-h2jw) |
| 2026-09-07 | Make LocalFileAgent honor `ENABLE_INSECURE_AGENTS` when opening files named by file pointers, fixing an arbitrary file read by any user.  Rotate `APP_SECRET_TOKEN` and other secrets in `.env` if untrusted users had access. [GHSA-p347-7m45-694r](https://github.com/huginn/huginn/security/advisories/GHSA-p347-7m45-694r) |
| 2026-09-07 | Serve responses of LiquidOutputAgent, DataOutputAgent and other web request handlers with a sandboxing `Content-Security-Policy`, so that user-authored pages cannot act on Huginn as the viewer. [GHSA-p748-5grc-mcf5](https://github.com/huginn/huginn/security/advisories/GHSA-p748-5grc-mcf5) |
| 2026-09-07 | Stop shipping a fixed `APP_SECRET_TOKEN` in the Docker configurations, and generate a random seed password when `SEED_PASSWORD` is unset. |
| 2026-09-07 | Generate random default secrets for DataOutputAgent and LiquidOutputAgent. |
| 2026-09-07 | Enable Devise paranoid mode so that the password reset, unlock and confirmation forms do not reveal whether an account exists. |
| 2026-08-27 | Prevent Agents from being bound to other users' private Services. [GHSA-73v6-mq4f-33gw](https://github.com/huginn/huginn/security/advisories/GHSA-73v6-mq4f-33gw) |
| 2026-08-26 | Move HumanTaskAgent to the optional [huginn_human_task_agent](https://github.com/huginn/huginn_human_task_agent) gem, removing the unmaintained `rturk` and Erector dependencies from core. [#3727](https://github.com/huginn/huginn/pull/3727) |
| 2026-08-26 | Restrict manual event propagation to the current user's Agents and serialize propagation scans to prevent duplicate event delivery. [#3725](https://github.com/huginn/huginn/pull/3725) [#3726](https://github.com/huginn/huginn/pull/3726) |
| 2026-08-25 | Serialize concurrent execution of the same Agent across jobs, web requests, schedules, and runners. [#3724](https://github.com/huginn/huginn/pull/3724) |
| 2026-08-13 | Deduplicate queued periodic Agent runs to prevent jobs from piling up when workers are overloaded. [#3715](https://github.com/huginn/huginn/pull/3715) |
| 2026-07-29 | Improve Agent navigation search by matching Agent types and showing them in suggestions. [#3705](https://github.com/huginn/huginn/pull/3705) |
| 2026-07-29 | Raise MySQL `sort_buffer_size` for migrations involving native JSON columns. [#3704](https://github.com/huginn/huginn/pull/3704) |
| 2026-07-28 | Fix duplicate events in RaindropBookmarksAgent. [#3703](https://github.com/huginn/huginn/pull/3703) |
| 2026-07-27 | Improve Agent type picker search and show Agent descriptions in the results. [#3702](https://github.com/huginn/huginn/pull/3702) |
| 2026-06-20 | Prevent JavaScriptAgent code edits from occasionally being lost when saving. |
| 2026-06-12 | Sign file pointers emitted by file-handling agents and optionally reject unsigned pointers when consuming them.  New file-consuming agents require signed pointers by default. [#3669](https://github.com/huginn/huginn/pull/3669) |
| 2026-06-09 | Refresh Threads access tokens automatically before they expire. [#3667](https://github.com/huginn/huginn/pull/3667) |
| 2026-06-09 | Add Raindrop service and agents for watching and publishing bookmarks. [#3668](https://github.com/huginn/huginn/pull/3668) |
| 2026-05-24 | Improve the JSON editor with content-aware sizing, vertical resizing, and fullscreen mode. [#3641](https://github.com/huginn/huginn/issues/3641) |
| 2026-05-23 | Remove the obsolete AdiosoAgent. [#3662](https://github.com/huginn/huginn/pull/3662) |
| 2026-05-16 | Upgrade the Docker Compose development database to MySQL 8.0. |
| 2026-05-10 | Add `Agent.fetch`, `Agent.fetchAll`, `URL`, and `URLSearchParams` to JavaScriptAgent. [#3626](https://github.com/huginn/huginn/pull/3626) |
| 2026-05-02 | Upgrade Ruby to 4.0. [#3638](https://github.com/huginn/huginn/pull/3638) |
| 2026-04-13 | Optionally use native JSON columns for serialized fields on MySQL and PostgreSQL, controlled by the `NATIVE_JSON_COLUMNS` environment variable. [#3612](https://github.com/huginn/huginn/pull/3612) |
| 2026-04-10 | Upgrade MySQL to 8.0 in the amd64 multi-process Docker image. [#3591](https://github.com/huginn/huginn/pull/3591) |
| 2026-04-04 | Rework Tumblr agents by replacing obsolete gems. [#3617](https://github.com/huginn/huginn/pull/3617) |
| 2026-04-04 | Switch TwitterStreamAgent from the unmaintained `twitter-stream` gem to `twitter`, removing the EventMachine dependency. [#3616](https://github.com/huginn/huginn/pull/3616) |
| 2026-04-01 | Replace the JSON editor with vanilla-jsoneditor.  Agent option values now support typed JSON (numbers, booleans, arrays, objects) in addition to strings. [#3609](https://github.com/huginn/huginn/pull/3609) |
| 2026-03-31 | Add Threads service and agents (ThreadsPublishAgent and ThreadsStreamAgent). [#3605](https://github.com/huginn/huginn/pull/3605) |
| 2026-03-31 | Add service reauthorization flow and improve Services UI. [#3606](https://github.com/huginn/huginn/pull/3606) [#3607](https://github.com/huginn/huginn/pull/3607) |
| 2026-03-29 | Remove CoffeeScript support from JavaScriptAgent.  Existing CoffeeScript agents are automatically migrated to JavaScript. [#3595](https://github.com/huginn/huginn/pull/3595) |
| 2026-03-29 | Refresh Dropbox and Weibo integrations. [#3594](https://github.com/huginn/huginn/pull/3594) |
| 2026-03-21 | CoffeeScript support in JavaScriptAgent is now optional.  The `coffee-script` gem is still included by default but will be removed in a future release. [#3584](https://github.com/huginn/huginn/pull/3584) |
| 2026-03-20 | Add OpenAI ChatCompletion and Image agents for interacting with OpenAI-compatible APIs. [#3560](https://github.com/huginn/huginn/pull/3560) |
| 2026-03-20 | Upgrade Liquid to 5.12. [#3583](https://github.com/huginn/huginn/pull/3583) |
| 2026-03-19 | Replace deprecated `google-api-client` with `google-apis-calendar_v3` in GoogleCalendarPublishAgent. [#3579](https://github.com/huginn/huginn/pull/3579) |
| 2026-03-19 | Add multi-arch (amd64 + arm64) Docker build. [#3577](https://github.com/huginn/huginn/pull/3577) |
| 2026-03-19 | Upgrade Font Awesome to 7. [#3578](https://github.com/huginn/huginn/pull/3578) |
| 2026-03-18 | Fix SMTP TLS configuration for net-smtp 0.5+. [#3576](https://github.com/huginn/huginn/pull/3576) |
| 2026-03-15 | Replace Unicorn with single-threaded Puma. [#3573](https://github.com/huginn/huginn/pull/3573) |
| 2026-03-08 | Upgrade to Ruby 3.4 and Rails 8.1.  Enable YJIT and Bootsnap precompile in production. [#3567](https://github.com/huginn/huginn/pull/3567) [#3569](https://github.com/huginn/huginn/pull/3569) |
| 2026-03-08 | Replace HyPDF with pdf-reader in PdfInfoAgent. [#3564](https://github.com/huginn/huginn/pull/3564) |
| 2025-03-23 | Fix default scenario iTunes URL. [#3492](https://github.com/huginn/huginn/pull/3492) |
| 2025-01-14 | Fix missing Rails timezone identifiers. [#3485](https://github.com/huginn/huginn/pull/3485) |
| 2024-12-31 | Fix race condition in DelayAgent. [#3478](https://github.com/huginn/huginn/pull/3478) |
| 2024-11-19 | Allow the GET method for OmniAuth. [#3469](https://github.com/huginn/huginn/pull/3469) |
| 2024-11-19 | Conditionally enable faraday-gzip depending on the Faraday backend. [#3468](https://github.com/huginn/huginn/pull/3468) |
| 2024-11-17 | Enhance GoogleTranslationAgent by adding support for "merge" mode and translation of any nested object with a single call of Cloud Translation API. [#3466](https://github.com/huginn/huginn/pull/3466) |
| 2024-11-04 | Restore usability the Agent type picker and Scenario icon picker partially broken for a long time.<br>Update Font-Awesome icons to version 6. [#3459](https://github.com/huginn/huginn/pull/3459) |
| 2024-10-27 | WebsiteAgent can output raw XPath values by enabling the `raw` option, effectively obsoleting the `array` option which is now called `single_array`. [#3457](https://github.com/huginn/huginn/pull/3457) |
| 2024-10-26 | Fix huginn_agent gems for the Zeitwerk loader. [#3451](https://github.com/huginn/huginn/pull/3451) |
| 2024-10-26 | LiquidOutputAgent supports a new option `line_break_is_lf`. [#3456](https://github.com/huginn/huginn/pull/3456) |
| 2024-10-26 | LiquidOutputAgent supports ETag. [#3455](https://github.com/huginn/huginn/pull/3455) |
| 2024-05-01 | Web requesting agents can handle invalid characters by replacing them with U+FFFD. [#3336](https://github.com/huginn/huginn/pull/3336) |
| 2024-05-01 | Allow setting ActionMailer read and open timeouts. [#3361](https://github.com/huginn/huginn/pull/3361) |
| 2024-05-01 | Add support for `ttl` and `monospace` to PushoverAgent. [#3389](https://github.com/huginn/huginn/pull/3389) |
| 2024-04-30 | Use unicorn (instead of webrick) in production. [#3387](https://github.com/huginn/huginn/pull/3387) |
| 2023-11-19 | Use Pirate Weather with the WeatherAgent. [#3317](https://github.com/huginn/huginn/pull/3317) |
| 2023-07-17 | Add a new option to DelayAgent: `emit_interval`. [#3301](https://github.com/huginn/huginn/pull/3301) |
| 2023-07-16 | New Liquid filter: `fromjson`. [#3298](https://github.com/huginn/huginn/pull/3298) |
| 2023-07-10 | DelayAgent can sort buffered events with user-given sort keys when emitting them. [#3294](https://github.com/huginn/huginn/pull/3294) |
| 2023-07-04 | Agent show page shows controller agents. [#3290](https://github.com/huginn/huginn/pull/3290) |
| 2023-07-02 | PostAgent can parse a JSON body when the `parse_body` is set to true. [#3287](https://github.com/huginn/huginn/pull/3287) |
| 2023-06-27 | TriggerAgent allows an empty string value in a rule. [#3284](https://github.com/huginn/huginn/pull/3284) |
| 2023-06-27 | New Liquid features: the `hex_encode` and `hex_decode` filters and `uuidv4` tag. [#3285](https://github.com/huginn/huginn/pull/3285) |
| 2023-06-23 | JavaScriptAgent can access storage provided by KeyValueStoreAgent via `this.kvs`. [#3280](https://github.com/huginn/huginn/pull/3280) |
| 2023-06-18 | Add Re-emit and Delete buttons to the event show page. [#3276](https://github.com/huginn/huginn/pull/3276) |
| 2023-06-07 | Upgrade various gems that have been out-of-date for a long time. [#3216](https://github.com/huginn/huginn/pull/3216) |
| 2023-05-09 | Upgrade Ruby to 3.2 after 2.7 reached its end of life.  Migrate from CoffeeScript to JavaScript. [#3216](https://github.com/huginn/huginn/pull/3216) |
| 2023-04-17 | Remove `GrowlAgent`. |
| 2023-04-15 | Add KeyValueStoreAgent. [#3247](https://github.com/huginn/huginn/pull/3247) |
| 2023-03-12 | Twitter agents are improved so that every tweet event has an `expanded_text` in it. [3230](https://github.com/huginn/huginn/pull/3230) |
| 2023-03-01 | Rails is upgraded to 6.1. [3217](https://github.com/huginn/huginn/pull/3217) |
| 2023-02-19 | Add a new Liquid filter named `regex_extract`. [3220](https://github.com/huginn/huginn/pull/3220) |
| 2023-02-18 | Fix permissions on /app in the Docker images. [3218](https://github.com/huginn/huginn/pull/3218) |
| 2023-02-06 | BoxcarAgent is removed; the service is long gone. |
| 2022-12-15 | DataOutputAgent Add dc namespace option. [3189](https://github.com/huginn/huginn/pull/3189) |
| 2022-08-18 | Upgrade Ruby to 2.7 and update various gems to address security issues. [3055](https://github.com/huginn/huginn/pull/3055) |
| 2022-03-26 | Add a Liquid variable referring to the agent itself as `_agent_`. [3104](https://github.com/huginn/huginn/pull/3104) |
| 2022-01-08 | BasecampAgent is removed, which was written for the obsoleted API. [3056](https://github.com/huginn/huginn/pull/3056) |
| 2022-01-04 | ImapFolderAgent supports the Google XOAUTH2 authentication. [2712](https://github.com/huginn/huginn/pull/2712) |
| 2022-01-04 | TwitterPublishAgent emits `tweet_url`.  It takes optional parameters for the status update API. [3053](https://github.com/huginn/huginn/pull/3053) |
| 2021-12-29 | WunderlistAgent is deleted long after the service shutdown. [3052](https://github.com/huginn/huginn/pull/3052) |
| 2021-12-18 | TwilioAgent gets a client library update. [2960](https://github.com/huginn/huginn/pull/2960) |
| 2021-12-18 | TwitterPublishAgent supports the merge mode.  It takes optional parameters for the status update API. [3044](https://github.com/huginn/huginn/pull/3044) |
| 2021-12-17 | Migrate to GitHub Actions as CI from Travis CI and fix Docker builds |
| 2021-12-17 | Ruby is upgraded to 2.6 |
| 2021-04-14 | TelegramAgent can send multiple media files in one message [2962](https://github.com/huginn/huginn/pull/2962) |
| 2021-04-14 | TelegramAgent supports `markdownv2` as the parse mode [2969](https://github.com/huginn/huginn/pull/2969) |
| 2021-02-20 | TwitterStreamAgent supports the `include_retweet` option [2918](https://github.com/huginn/huginn/pull/2918) |
| 2021-02-20 | EmailAgent can run on schedule [2911](https://github.com/huginn/huginn/pull/2911) |
| 2020-11-13 | Add a `payload` option to ManualEventAgent [2901](https://github.com/huginn/huginn/pull/2901) |
| 2020-08-14 | SlackAgent accepts `blocks` [2854](https://github.com/huginn/huginn/pull/2854) |
| 2020-07-22 | Fix request parameter glitches in WebsiteAgent [2844](https://github.com/huginn/huginn/pull/2844) |
| 2020-07-10 | Support SMTP_DELIVERY_METHOD=sendmail instead of SMTP [2819](https://github.com/huginn/huginn/pull/2819) |
| 2020-05-27 | Upgrade Rails to 6.0 [2805](https://github.com/huginn/huginn/pull/2805) |
| 2020-04-25 | TwilioAgent allows messages up to 1600 characters in length [2756](https://github.com/huginn/huginn/pull/2756) |
| 2020-04-04 | Upgrade ubuntu versions of docker images to 18.04. [2603](https://github.com/huginn/huginn/pull/2603) **If you are using the `huginn/huginn` image with a internal MySQL database, back up your database volume before updating**  |
| 2020-03-31 | Add FUNDING.yml [2728](https://github.com/huginn/huginn/pull/2728) |
| 2020-03-30 | Improve formatting of OpenShift documentation [2724](https://github.com/huginn/huginn/pull/2724) |
| 2020-03-30 | Fix deployment via OpenShift [2726](https://github.com/huginn/huginn/pull/2726) |
| 2020-03-29 | Fix UserLocationAgent never displayed the course of the user [2709](https://github.com/huginn/huginn/pull/2709) |
| 2020-03-29 | Allow email agent to dry run [2706](https://github.com/huginn/huginn/pull/2706) |
| 2020-02-29 | Allow slack agent to dry run [2694](https://github.com/huginn/huginn/pull/2694) |
| 2020-02-29 | Upgrade rake and nokogiri to fix CVEs [2698](https://github.com/huginn/huginn/pull/2698) |
| 2020-02-16 | Simplify the download of the latest version of jq [2683](https://github.com/huginn/huginn/pull/2683) |
| 2020-02-11 | Make sure to download the latest release of jq from GitHub [2681](https://github.com/huginn/huginn/pull/2681) |
| 2020-02-06 | Install the latest jq for JqAgent [2675](https://github.com/huginn/huginn/pull/2675) |
| 2020-01-11 | Drop support for Ruby 2.3 which reached EOL |
| 2020-01-11 | Add Jq Agent [2665](https://github.com/huginn/huginn/pull/2665) |
| 2020-01-10 | Update README.md about dockers images, adds details about seeding [2669](https://github.com/huginn/huginn/pull/2669) |
| 2020-01-09 | Upgrade mini-racer to 0.2.9 and libv8 to 7.3.492.27.1 [2664](https://github.com/huginn/huginn/pull/2664) |
| 2020-01-07 | Allow Agents injected as GEMs to define a UI [2659](https://github.com/huginn/huginn/pull/2659) |
| 2019-12-19 | Upgrade rack to 2.0.8 to fix CVE [2651](https://github.com/huginn/huginn/pull/2651) |
| 2019-12-19 | Fix TravisCI build [2650](https://github.com/huginn/huginn/pull/2650) |
| 2019-12-18 | Fix link to andrewcurioso/huginn [2647](https://github.com/huginn/huginn/pull/2647) |
| 2019-12-14 | Sql installation info [2646](https://github.com/huginn/huginn/pull/2646) |
| 2019-12-14 | FIX broken link to docker container [2645](https://github.com/huginn/huginn/pull/2645) |
| 2019-12-13 | fix: password prompt at sql secure step [2643](https://github.com/huginn/huginn/pull/2643) |
| 2019-12-08 | Allow dry-run of PushoverAgent [2640](https://github.com/huginn/huginn/pull/2640) |
| 2019-12-03 | Prevent `GoogleCalendar.open` from raising exception in ensure block [2634](https://github.com/huginn/huginn/pull/2634) |
| 2019-12-03 | Upgrade rubies to the latest minor releases [2630](https://github.com/huginn/huginn/pull/2630) |
| 2019-11-27 | Upgrade Feedjira to 3.1.0 that improves RssAgent [2629](https://github.com/huginn/huginn/pull/2629) |
| 2019-11-16 | email is the plural of email [2623](https://github.com/huginn/huginn/pull/2623) |
| 2019-11-10 | Upgrade loofah and nokogiri [2621](https://github.com/huginn/huginn/pull/2621) |
| 2019-10-06 | Escape MySQL database name during migration [2608](https://github.com/huginn/huginn/pull/2608) |
| 2019-10-03 | Upgrade typhoeus to fix obscure error SSL validation error [2602](https://github.com/huginn/huginn/pull/2602) |
| 2019-09-14 | Do not sanitize `@body` in a text part in EmailAgent [2595](https://github.com/huginn/huginn/pull/2595) |
| 2019-08-25 | Make JavaScript Agent optional [2590](https://github.com/huginn/huginn/pull/2590) |
| 2019-08-17 | Remove support for the Weather Underground API [2396](https://github.com/huginn/huginn/pull/2396) |
| 2019-08-17 | Add ability to reemit all of an Agent's events from the UI [2573](https://github.com/huginn/huginn/pull/2573) |
| 2019-08-17 | Improve Utils.normalize_uri() [2585](https://github.com/huginn/huginn/pull/2585) |
| 2019-08-12 | Upgrade `nokogiri` to 1.10.4 for CVE-2019-5477 [2582](https://github.com/huginn/huginn/pull/2582) |
| 2019-08-01 | Add `group_by` liquid filter [2572](https://github.com/huginn/huginn/pull/2572) |
| 2019-07-29 | Upgrade `mini_magic`, fix focus rspec filter limiting test suit on CI [2568](https://github.com/huginn/huginn/pull/2568) |
| 2019-07-28 | Fix description of `EmailDigestAgent` [2567](https://github.com/huginn/huginn/pull/2567) |
| 2019-07-27 | Increase `TelegramAgent` Caption Length [2560](https://github.com/huginn/huginn/pull/2560) |
| 2019-06-30 | Install Node 10 instead of Node 0.12 in the install guide [2551](https://github.com/huginn/huginn/pull/2551) |
| 2019-06-10 | Improve Docker README.md [2546](https://github.com/huginn/huginn/pull/2546) |
| 2019-05-19 | Update `liquid` to the latest version 4.0.3 [2536](https://github.com/huginn/huginn/pull/2536) |
| 2019-05-07 | Add `drop_pending_events` option to `AgentControllerConcern` [2532](https://github.com/huginn/huginn/pull/2532) |
| 2019-04-30 | Update `nokogiri` for CVEs [2531](https://github.com/huginn/huginn/pull/2531) |
| 2019-04-28 | Set `inbound_event` when creating `AgentLog` entries [2530](https://github.com/huginn/huginn/pull/2530) |
| 2019-04-18 | Replace rubyracer with mini_racer, dropped support for Debian 7 aka Wheezy [1961](https://github.com/huginn/huginn/pull/1961) |
| 2019-04-16 | Force SNI support in Net modules for IMAP/POP3/SMTP [2523](https://github.com/huginn/huginn/pull/2523) |
| 2019-04-15 | Upgrade `devise` to fix CVE [2525](https://github.com/huginn/huginn/pull/2525) |
| 2019-04-14 | Set Heroku stack to `heroku-18` in app.json [2524](https://github.com/huginn/huginn/pull/2524) |
| 2019-03-29 | Add digest filters to our Liquid engine [2516](https://github.com/huginn/huginn/pull/2516) |
| 2019-03-29 | Add Liquid based rule support to `TriggerAgent` [2514](https://github.com/huginn/huginn/pull/2514) |
| 2019-03-29 | Add a `delete` option to `ImapFolderAgent` [2515](https://github.com/huginn/huginn/pull/2515) |
| 2019-03-17 | Update `rails` for CVEs [2508](https://github.com/huginn/huginn/pull/2508) |
| 2019-03-02 | Revert "Update DataOutputAgent accept header for browser compatibilit… [2499](https://github.com/huginn/huginn/pull/2499) |
| 2019-02-14 | Improve description of `TriggerAgent` [2489](https://github.com/huginn/huginn/pull/2489) |
| 2019-01-29 | Add `event_headers` support to `ImapFolderAgent` [2476](https://github.com/huginn/huginn/pull/2476) |
| 2019-01-26 | Make the `mail` gem use real-world encoders for some Japanese charsets [2477](https://github.com/huginn/huginn/pull/2477) |
| 2019-01-25 | Update `jsonpath` gem [2474](https://github.com/huginn/huginn/pull/2474) |
| 2019-01-25 | Ddd jpg as renderType to phantomjscloud setting [2470](https://github.com/huginn/huginn/pull/2470) |
| 2019-01-09 | Update manual installation instructions [2461](https://github.com/huginn/huginn/pull/2461) |
| 2019-01-08 | Improve #2434 (Add HTTP Headers to Webhook Agent) [2454](https://github.com/huginn/huginn/pull/2454) |
| 2019-01-08 | Fix for Bundler 2 [2455](https://github.com/huginn/huginn/pull/2455) |
| 2019-01-07 | Winter cleaning [2452](https://github.com/huginn/huginn/pull/2452) |
| 2019-01-07 | Persist override of HUGINN_PORT [2448](https://github.com/huginn/huginn/pull/2448) |
| 2018-12-15 | Bump `capistrano` to latest version to avoid OpenSSL error [2437](https://github.com/huginn/huginn/pull/2437) |
| 2018-12-02 | Update `rails` to 5.2.1.1 for CVE-2018-16476 [2428](https://github.com/huginn/huginn/pull/2428) |
| 2018-11-22 | Bump `rack and` `nokogiri` [2425](https://github.com/huginn/huginn/pull/2425) |
| 2018-11-21 | Improve usability of `DelayAgent` [2422](https://github.com/huginn/huginn/pull/2422) |
| 2018-11-15 | Bug fix: restrict IFS to only the read builtin [2413](https://github.com/huginn/huginn/pull/2413) |
| 2018-11-14 | Added better validations for the `WatherAgent`. [2414](https://github.com/huginn/huginn/pull/2414) |
| 2018-11-03 | Updated link to Kitematic [2406](https://github.com/huginn/huginn/pull/2406) |
| 2018-10-29 | Move method `is_positive_integer?` to "agent.rb" [2402](https://github.com/huginn/huginn/pull/2402) |
| 2018-10-12 | Do not seed databnase when a user exists [2386](https://github.com/huginn/huginn/pull/2386) |
| 2018-10-12 | Fix name of Twitter event field in `TwitterUserAgent` [2388](https://github.com/huginn/huginn/pull/2388) |
| 2018-10-03 | Delete stale delayed_job pid file when starting docker containers [2385](https://github.com/huginn/huginn/pull/2385) |
| 2018-10-03 | Update `jsonpath` to 0.9.4 [2383](https://github.com/huginn/huginn/pull/2383) |
| 2018-10-03 | Added support for MySQL 8 and MariaDB 10.3. Dropped support for MySQL < 5.5 and PostgreSQL < 9.2 [2384](https://github.com/huginn/huginn/pull/2384) |
| 2018-08-30 | Support merge mode in `JsonParseAgent`  [2353](https://github.com/huginn/huginn/pull/2353) |
| 2018-08-27 | Docker: extract heredocs from multi-process init and update docker-compose files [2298](https://github.com/huginn/huginn/pull/2298) |
| 2018-08-18 | Remove `GoogleFlightsAgent` [2351](https://github.com/huginn/huginn/pull/2351) |
| 2018-08-07 | Fix IMAP encoding issues [2346](https://github.com/huginn/huginn/pull/2346) |
| 2018-08-07 | Upgrade rubies to their latest patch release [2267](https://github.com/huginn/huginn/pull/2267) |
| 2018-08-07 | Fix "already retweeted" error detection [2174](https://github.com/huginn/huginn/pull/2174) |
| 2018-08-07 | Update twitter-stream and its dependency, eventmachine [2345](https://github.com/huginn/huginn/pull/2345) |
| 2018-08-01 | Respect WEB_CONCURRENCY env in unicorn.rb.example [2342](https://github.com/huginn/huginn/pull/2342) |
| 2018-07-31 | Update DataOutputAgent accept header for browser compatibility [2338](https://github.com/huginn/huginn/pull/2338) |
| 2018-07-16 | Make 'expected_receive_period_in_days' optional [2333](https://github.com/huginn/huginn/pull/2333) |
| 2018-07-14 | Fix "working?" of PostAgent [2329](https://github.com/huginn/huginn/pull/2329) |
| 2018-06-22 | Bump sprockets version [2321](https://github.com/huginn/huginn/pull/2321) |
| 2018-06-17 | Upgrade to Rails 5.2 [2266](https://github.com/huginn/huginn/pull/2266) |
| 2018-06-17 | Add link for darksky api key since wunderground no longer free [2313](https://github.com/huginn/huginn/pull/2313) |
| 2018-06-08 | Update google_translation_agent.rb [2309](https://github.com/huginn/huginn/pull/2309) |
| 2018-06-04 | Improve logic of "working?" in MqttAgent [2307](https://github.com/huginn/huginn/pull/2307) |
| 2018-05-18 | Pass URLs to Telegram API directly [2285](https://github.com/huginn/huginn/pull/2285) |
| 2018-05-02 | Bump binding of caller to fix incompatibility with ruby 2.5 [2276](https://github.com/huginn/huginn/pull/2276) |
| 2018-04-30 | Bump rails-html-sanitizer to 1.0.4 to address CVE [2274](https://github.com/huginn/huginn/pull/2274) |
| 2018-04-28 | Add ssl support for mail config [2270](https://github.com/huginn/huginn/pull/2270) |
| 2018-04-21 | PushoverAgent: HTML message support [2264](https://github.com/huginn/huginn/pull/2264) |
| 2018-04-04 | Allow to run on ruby 2.5 and fix warnings [2216](https://github.com/huginn/huginn/pull/2216) |
| 2018-04-04 | [#2248] Allow the `PostAgent` to consume arrays [2249](https://github.com/huginn/huginn/pull/2249) |
| 2018-03-21 | Update loofah due to CVE-2018-8048 [2243](https://github.com/huginn/huginn/pull/2243) |
| 2018-02-13 | Clarify xpath usage with example [2217](https://github.com/huginn/huginn/pull/2217) |
| 2018-02-03 | Fix syntax error in Website Agent description [2207](https://github.com/huginn/huginn/pull/2207) |
| 2018-01-31 | Upgrade nokogiri to 1.8.2 to address vulnerabilities found in libxml2 [2205](https://github.com/huginn/huginn/pull/2205) |
| 2018-01-29 | Split long Telegram messages [2171](https://github.com/huginn/huginn/pull/2171) |
| 2018-01-08 | Rescue ZeroDivisionError on validation [2189](https://github.com/huginn/huginn/pull/2189) |
| 2018-01-05 | Fix Liquid interpolation in TwilioAgent helper methods [2187](https://github.com/huginn/huginn/pull/2187) |
| 2018-01-02 | Fix Docker testing README for better GitHub readability [2183](https://github.com/huginn/huginn/pull/2183) |
| 2017-12-01 | Add `array` extraction option to WebsiteAgent in HTML/XML mode [2170](https://github.com/huginn/huginn/pull/2170) |
| 2017-11-30 | Add options to Telegram Agent [2168](https://github.com/huginn/huginn/pull/2168) |
| 2017-11-11 | Upgrade Dropbox Agents to new v2 API [2146](https://github.com/huginn/huginn/pull/2146) |
| 2017-11-11 | Add proxy support for WebRequestConcern [2157](https://github.com/huginn/huginn/pull/2157) |
| 2017-11-11 | Allow usage of custom Liquid tags in LiquidOutputAgent [2160](https://github.com/huginn/huginn/pull/2160) |
| 2017-10-30 | Add a workaround for broken AlreadyRetweeted error detection [2155](https://github.com/huginn/huginn/pull/2155) |
| 2017-10-27 | Clarifying no authentication scenario [2153](https://github.com/huginn/huginn/pull/2153) |
| 2017-10-22 | Make Docker image runnable as non-root user [2112](https://github.com/huginn/huginn/pull/2112) |
| 2017-10-16 | Fix running specs with guard and spring [2145](https://github.com/huginn/huginn/pull/2145) |
| 2017-10-11 | Do not treat already retweeted/favorited error as failure [2140](https://github.com/huginn/huginn/pull/2140) |
| 2017-10-03 | Make TelegramAgent FormConfigurable, DryRunable and add logging [2138](https://github.com/huginn/huginn/pull/2138) |
| 2017-09-21 | Fix Run Event Propagation search action [2124](https://github.com/huginn/huginn/pull/2124) |
| 2017-09-21 | Update to nokogiri 1.8.1 [2132](https://github.com/huginn/huginn/pull/2132) |
| 2017-09-20 | Update rubies: 2017-09 [2129](https://github.com/huginn/huginn/pull/2129) |
| 2017-09-19 | Fix default scenario links [2123](https://github.com/huginn/huginn/pull/2123) |
| 2017-09-19 | Upgrade jquery.jsoneditor to handle null values [2127](https://github.com/huginn/huginn/pull/2127) |
| 2017-09-16 | Update Ruby version in instructions [2015](https://github.com/huginn/huginn/pull/2015) |
| 2017-09-16 | Handle lazy loading of Agents in gems during Agent.receive! [2125](https://github.com/huginn/huginn/pull/2125) |
| 2017-09-16 | Fix dry-run modal when clicking on icon in 'Dry Run' button [2126](https://github.com/huginn/huginn/pull/2126) |
| 2017-09-16 | OpenShift v3 quickstart [2108](https://github.com/huginn/huginn/pull/2108) |
| 2017-09-15 | Tweets view of `TwitterStreamAgent` has been enhanced. [2122](https://github.com/huginn/huginn/pull/2122) |
| 2017-09-11 | Do not instantiate all records when liquidizing a record collection [2119](https://github.com/huginn/huginn/pull/2119) |
| 2017-09-09 | Agent objects in Liquid templating now have new properties `working` and `url`. [2118](https://github.com/huginn/huginn/pull/2118) |
| 2017-09-06 | `DataOutputAgent` includes an icon in a podcast feed. [2114](https://github.com/huginn/huginn/pull/2114) |
| 2017-09-06 | Add documentation for `force_stop` rake task [2115](https://github.com/huginn/huginn/pull/2115) |
| 2017-09-05 | Fix flaky spec [2113](https://github.com/huginn/huginn/pull/2113) |
| 2017-09-05 | `DataOutputAgent` can properly output an RSS feed with items containing  multiple categories, enclosures, etc. [2110](https://github.com/huginn/huginn/pull/2110) |
| 2017-09-04 | Replace references to https://github.com/cantino/huginn with huginn/huginn [2106](https://github.com/huginn/huginn/pull/2106) |
| 2017-09-01 | Switch back to the upstream heroku-buildpack-graphviz [2105](https://github.com/huginn/huginn/pull/2105) |
| 2017-08-31 | Prevent PeakDetectorAgent from storing invalid data in it's memory [2103](https://github.com/huginn/huginn/pull/2103) |
| 2017-08-10 | Upgrade omniauth to prevent Hashie warning [2084](https://github.com/huginn/huginn/pull/2084) |
| 2017-08-10 | Load .env.test instead of .env.development when running rspec [2083](https://github.com/huginn/huginn/pull/2083) |
| 2017-08-08 | Add logging output for pushover agent [2081](https://github.com/huginn/huginn/pull/2081) |
| 2017-08-07 | `ImapFolderAgent` can now include a `Message-ID` and optionally a raw mail blob in each created event. [2076](https://github.com/huginn/huginn/pull/2076) |
| 2017-08-06 | Increase upper user name limit to 190 [2078](https://github.com/huginn/huginn/pull/2078) |
| 2017-08-01 | `GrowlAgent` supports new API parameters `sticky`, `priority` and `callback_url`. [2074](https://github.com/huginn/huginn/pull/2074) |
| 2017-07-31 | `PostAgent` now has a `merge` mode that can be enabled via the `output_mode` new option. [2069](https://github.com/huginn/huginn/pull/2069) |
| 2017-07-27 | Add validations for `mode` values in EventFormattingAgent [2070](https://github.com/huginn/huginn/pull/2070) |
| 2017-07-25 | Improve documentation of Website Agent [2066](https://github.com/huginn/huginn/pull/2066) |
| 2017-07-21 | Upgrade mysql2 gem to 0.4.8 [2065](https://github.com/huginn/huginn/pull/2065) |
| 2017-07-20 | Agent editor has a selectable `contollers` field. [2063](https://github.com/huginn/huginn/pull/2063) |
| 2017-07-20 | Receivers are now inherited when cloning an agent. [2063](https://github.com/huginn/huginn/pull/2063)|
| 2017-07-19 | Replace references of `cantino/huginn` with `huginn/huginn` [2062](https://github.com/huginn/huginn/pull/2062) |
| 2017-07-18 | `DigestAgent` gets a new option `retained_events`. [2041](https://github.com/huginn/huginn/pull/2041) |
| 2017-07-10 | `CommanderAgent` can now refer to `target` to determine what to do for each target agent. [2053](https://github.com/huginn/huginn/pull/2053)   |
| 2017-07-10 | Update Google API Client. May break backwards compatibility for GoogleCalendarPublishAgent. [2047](https://github.com/huginn/huginn/pull/2047)   |
| 2017-07-09 | Add runit-information for Debian Stretch [2048](https://github.com/huginn/huginn/pull/2048) |
| 2017-07-01 | Improve Capistrano configuration [2045](https://github.com/huginn/huginn/pull/2045) |
| 2017-06-06 | Addressed the problem with MySQL resetting auto_increment after events get emptied and the server reboots. [1974](https://github.com/huginn/huginn/pull/1974), [2014](https://github.com/huginn/huginn/pull/2014) |
| 2017-06-01 | Upgrade letter_opener_web version to 1.3.1 to support Rails 5. [2026](https://github.com/huginn/huginn/pull/2026) |
| 2017-05-31 | Downgrade ruby in Gemfile.lock to Heroku supported version [2024](https://github.com/huginn/huginn/pull/2024) |
| 2017-05-31 | Build and publish huginn/huginn-test [2016](https://github.com/huginn/huginn/pull/2016) |
| 2017-05-30 | Support Ruby 2.4. [1876](https://github.com/huginn/huginn/pull/1876) |
| 2017-05-25 | PeakDetectorAgent now has a configurable `search_url`. [2013](https://github.com/huginn/huginn/pull/2013) |
| 2017-05-24 | Add test docker image [2002](https://github.com/huginn/huginn/pull/2002) |
| 2017-05-19 | Improve docker environment variable documentation [2007](https://github.com/huginn/huginn/pull/2007) |
| 2017-05-19 | Upgrade Rails to 5.1. [1912](https://github.com/huginn/huginn/pull/1912) |
| 2017-05-18 | `ShellCommandAgent` gets a new option `unbundle`. [1990](https://github.com/huginn/huginn/pull/1990) |
| 2017-05-17 | Change docker image namespace [2004](https://github.com/huginn/huginn/pull/2004) |
| 2017-05-11 | Switch graphviz heroku buildpack to a fork to support new heroku stack [1998](https://github.com/huginn/huginn/pull/1998) |
| 2017-05-11 | Update Nokogiri to 1.7.2 [2000](https://github.com/huginn/huginn/pull/2000) |
| 2017-05-11 | `PeakDetectorAgent` gets a new option `min_events`. [1924](https://github.com/huginn/huginn/pull/1924) |
| 2017-05-11 | Switch back to the much improved `jsonpath` gem after `jsonpathv2` gets merged to mainline. [1996](https://github.com/huginn/huginn/pull/1996), [1997](https://github.com/huginn/huginn/pull/1997), [2017](https://github.com/huginn/huginn/pull/2017) |
| 2017-05-01 | Revert "Protect the latest event from automatic deletion when using MySQL" [1993](https://github.com/huginn/huginn/pull/1993) |
| 2017-04-27 | Add custom response header support to DataOutputAgent, WebhookAgent and LiquidOutputAgent. [1977](https://github.com/huginn/huginn/pull/1977) |
| 2017-04-27 | Upgrade Liquid to 4.0. [1982](https://github.com/huginn/huginn/pull/1982) |
| 2017-04-26 | Add `GoogleTranslationAgent`. [1978](https://github.com/huginn/huginn/pull/1978) |
| 2017-04-23 | Rss agent dynamic cleanup [1733](https://github.com/huginn/huginn/pull/1733) |
| 2017-04-21 | Twilio receiver fix [1980](https://github.com/huginn/huginn/pull/1980) |
| 2017-04-19 | Add another method to ping yourself from huginn [1970](https://github.com/huginn/huginn/pull/1970) |
| 2017-04-19 | `DataOutputAgent` now serves RSS output as `application/rss+xml` by default. (existing agents are automatically configured to use `text/xml`) [1973](https://github.com/huginn/huginn/pull/1973) |
| 2017-04-12 | Set created_at of dry-runned event to the current time [1965](https://github.com/huginn/huginn/pull/1965) |
| 2017-04-10 | Cleanup openshift configuration since it is not supported [1954](https://github.com/huginn/huginn/pull/1954) |
| 2017-04-08 | Add `TumblrLikesAgent`. [1923](https://github.com/huginn/huginn/pull/1923) |
| 2017-04-05 | Fix #1799 by linking to Liquid docs [1953](https://github.com/huginn/huginn/pull/1953) |
| 2017-03-31 | `ChangeDetectorAgent` can now refer to `last_property`. [1950](https://github.com/huginn/huginn/pull/1950) |
| 2017-03-26 | Update Nokogiri to 1.7.1 [1947](https://github.com/huginn/huginn/pull/1947) |
| 2017-03-21 | action_mailer initializer usability fixes [1942](https://github.com/huginn/huginn/pull/1942) |
| 2017-03-18 | Do not allow to "become" a deactivated user [1938](https://github.com/huginn/huginn/pull/1938) |
| 2017-03-17 | docker: generate Rails secret at first run if not configured [1931](https://github.com/huginn/huginn/pull/1931) |
| 2017-03-17 | Fix multi-process image when not specifying  POSTGRES_PORT_5432_TCP_ADDR [1922](https://github.com/huginn/huginn/pull/1922) |
| 2017-03-16 | Fix View diagram : Too many agent to display (#1664) [1935](https://github.com/huginn/huginn/pull/1935) |
| 2017-03-12 | docker: DEBIAN_FRONTEND was missing "export" [1932](https://github.com/huginn/huginn/pull/1932) |
| 2017-03-12 | Update README.md with info on huginn_agent gem [1929](https://github.com/huginn/huginn/pull/1929) |
| 2017-03-07 | Remove some empty documentation files [1926](https://github.com/huginn/huginn/pull/1926) |
| 2017-03-07 | Enable include_sort_info in RssAgent [1925](https://github.com/huginn/huginn/pull/1925) |
| 2017-02-27 | Make feature specs more robust [1917](https://github.com/huginn/huginn/pull/1917) |
| 2017-02-27 | Allow path to accept stored credentials in shell_command_agent.rb [1911](https://github.com/huginn/huginn/pull/1911) |
| 2017-02-12 | Check for agent class file to determine if it's valid [1907](https://github.com/huginn/huginn/pull/1907) |
| 2017-02-05 | Explain time zone labels [1902](https://github.com/huginn/huginn/pull/1902) |
| 2017-02-03 | Fix devise confirmation form, unify unlock form [1897](https://github.com/huginn/huginn/pull/1897) |
| 2017-02-01 | Order TwitterStreamAgents in setup_workers [1890](https://github.com/huginn/huginn/pull/1890) |
| 2017-02-01 | `GoogleFlightsAgent` supports choice of carrier and alliance. [1878](https://github.com/huginn/huginn/pull/1878) |
| 2017-01-31 | Rename Delayed::Job failed scope to prevent warning [1889](https://github.com/huginn/huginn/pull/1889) |
| 2017-01-31 | Add titles to all pages [1884](https://github.com/huginn/huginn/pull/1884) |
| 2017-01-30 | Change "Abort" button to say "Cancel" [1885](https://github.com/huginn/huginn/pull/1885) |
| 2017-01-29 | `WebhookAgent` can redirect to any URL after successful submission. [1923](https://github.com/huginn/huginn/pull/1923) |
| 2017-01-28 | Let default table inherit the boostrap #table css style [1883](https://github.com/huginn/huginn/pull/1883) |
| 2017-01-28 | Allow Redirect Requests [1881](https://github.com/huginn/huginn/pull/1881) |
| 2017-01-20 | Fix scenario import when merges are required [1877](https://github.com/huginn/huginn/pull/1877) |
| 2017-01-08 | Fix #1863 validation issue with schedule names [1864](https://github.com/huginn/huginn/pull/1864) |
| 2017-01-08 | Fix #1853 by hardcoding protocol on image. [1854](https://github.com/huginn/huginn/pull/1854) |
| 2017-01-08 | Credential create should use ace too [1865](https://github.com/huginn/huginn/pull/1865) |
| 2017-01-08 | Cleanup [1866](https://github.com/huginn/huginn/pull/1866) |
| 2017-01-07 | Default selected value for scenario.icon select [1861](https://github.com/huginn/huginn/pull/1861) |
| 2017-01-06 | Agent's id of each incoming event is accessible from Liquid and JavaScriptAgent. [1860](https://github.com/huginn/huginn/pull/1860) |
| 2017-01-06 | "Every X" schedules now run on fixed times. [1844](https://github.com/huginn/huginn/pull/1844) |
| 2017-01-03 | Twitter agents support "extended" tweets that are longer than 140 characters. [1847](https://github.com/huginn/huginn/pull/1847) |
| 2017-01-03 | Make migrations compatible with SQLite [1842](https://github.com/huginn/huginn/pull/1842) |
| 2017-01-01 | A new `include_sort_info` Agent option is added to help sort out an Nth event of a series of events created in a run. [1772](https://github.com/huginn/huginn/pull/1772) |
| 2016-12-31 | Fix HttpStatusAgent [1776](https://github.com/huginn/huginn/pull/1776) |
| 2016-12-29 | Upgrade rails to 5.0.1 [1841](https://github.com/huginn/huginn/pull/1841) |
| 2016-12-27 | Don't use the insecure git:// protocol when fetching git gems [1763](https://github.com/huginn/huginn/pull/1763) |
| 2016-11-30 | `RssAgent` includes podcast tag values in events created from a podcast feed. [1782](https://github.com/huginn/huginn/pull/1782) |
| 2016-11-28 | Remove `BeeperAgent` after Beeper.io shuts down. [1808](https://github.com/huginn/huginn/pull/1808) |
| 2016-11-27 | `WebsiteAgent` can interpolate via the `template` option after extraction. [1743](https://github.com/huginn/huginn/pull/1743), [1816](https://github.com/huginn/huginn/pull/1816) |
| 2016-11-27 | Disable automatic URL normalization and absolutization on `url` [1771](https://github.com/huginn/huginn/pull/1771) |
| 2016-11-26 | Add class of service chooser for Google Flights Agent [1778](https://github.com/huginn/huginn/pull/1778) |
| 2016-11-23 | Fix a double-decoding problem in RssAgent [1813](https://github.com/huginn/huginn/pull/1813) |
| 2016-11-22 | Cache Agent type select options in Agent#new [1804](https://github.com/huginn/huginn/pull/1804) |
| 2016-11-20 | Increase default database pool size to 20 [1805](https://github.com/huginn/huginn/pull/1805) |
| 2016-11-20 | `WebsiteAgent` provides a new extractor option `repeat`. [1769](https://github.com/huginn/huginn/pull/1769) |
| 2016-11-19 | Fixed the online documentation for the Weather Agent class. [1803](https://github.com/huginn/huginn/pull/1803) |
| 2016-11-14 | Fix typos in docker documentation [1792](https://github.com/huginn/huginn/pull/1792) |
| 2016-11-13 | Nitrous.io is shutting down [1789](https://github.com/huginn/huginn/pull/1789) |
| 2016-11-13 | Prevent submit from disabling on invalid json [1790](https://github.com/huginn/huginn/pull/1790) |
| 2016-11-13 | Remove additional nitrous files [1791](https://github.com/huginn/huginn/pull/1791) |
| 2016-11-03 | Revert the special treatment for CDATA introduced in #1071 [1770](https://github.com/huginn/huginn/pull/1770) |
| 2016-11-02 | Fix `url` handling of WebsiteAgent  [1766](https://github.com/huginn/huginn/pull/1766) |
| 2016-11-01 | Fix Stubhub test failures [1764](https://github.com/huginn/huginn/pull/1764) |
| 2016-10-31 | Convert a bunch of HTTP links to HTTPS [1757](https://github.com/huginn/huginn/pull/1757) |
| 2016-10-27 | `WebsiteAgent` now has improved encoding detection for HTML/XML documents. [1751](https://github.com/huginn/huginn/pull/1751) |
| 2016-10-27 | Ignore empty author and link entries in RssAgent [1754](https://github.com/huginn/huginn/pull/1754) |
| 2016-10-23 | Use the XPath expression `string(.)` instead of `.//text()` [1744](https://github.com/huginn/huginn/pull/1744) |
| 2016-10-17 | Normalize URL in `to_uri` and `uri_expand` liquid filters.                                                   |
| 2016-10-15 | Fix delayed_job_active_record overriding defaults [1736](https://github.com/huginn/huginn/pull/1736) |
| 2016-10-14 | Add as_object Liquid filter [1716](https://github.com/huginn/huginn/pull/1716) |
| 2016-10-14 | Retire ar_mysql_column_charset [1729](https://github.com/huginn/huginn/pull/1729) |
| 2016-10-11 | Agent form: ace-editor highlighting and theme [1727](https://github.com/huginn/huginn/pull/1727) |
| 2016-10-11 | Manual event agent validate JSON field before form submit [1728](https://github.com/huginn/huginn/pull/1728) |
| 2016-10-09 | Update forecast_io gem and language [1722](https://github.com/huginn/huginn/pull/1722) |
| 2016-10-09 | Update documentation [1725](https://github.com/huginn/huginn/pull/1725) |
| 2016-10-06 | `RssAgent` is reimplemented migrating its underlying feed parser from FeedNormalizer to Feedjira. [1564](https://github.com/huginn/huginn/pull/1564)     |
| 2016-10-05 | Migrate to Rails 5. [1688](https://github.com/huginn/huginn/pull/1688)                                      |
| 2016-10-05 | Improve URL normalization in `WebsiteAgent`. [1719](https://github.com/huginn/huginn/pull/1719)             |
| 2016-10-05 | `PushoverAgent` now treats parameter options as templates rather than default values. [1720](https://github.com/huginn/huginn/pull/1720) |
| 2016-09-30 | Fix escape characters of events when dry running [1715](https://github.com/huginn/huginn/pull/1715) |
| 2016-09-28 | Allow style tags in sanitized HTML [1712](https://github.com/huginn/huginn/pull/1712) |
| 2016-09-23 | Clarify path for a simple body_text event. [1705](https://github.com/huginn/huginn/pull/1705) |
| 2016-09-21 | Rescue from AR:SubclassNotFound and allow to delete agents [1695](https://github.com/huginn/huginn/pull/1695) |
| 2016-09-21 | Replace jquery.serializeObject with new implementation [1698](https://github.com/huginn/huginn/pull/1698) |
| 2016-09-21 | Ignore the fixture API key in WeatherAgent [1694](https://github.com/huginn/huginn/pull/1694) |
| 2016-09-19 | Add multipart file upload to `PostAgent`. [1690](https://github.com/huginn/huginn/pull/1690)                |
| 2016-09-16 | docker-compose version 2 [1681](https://github.com/huginn/huginn/pull/1681) |
| 2016-09-15 | `service_id` is a valid part of the agent_params [1686](https://github.com/huginn/huginn/pull/1686) |
| 2016-09-15 | interpolated response [1682](https://github.com/huginn/huginn/pull/1682) |
| 2016-09-14 | bundle update net-ssh to 3.0.x (to avoid deprecation warn on Ruby 2.3) [1683](https://github.com/huginn/huginn/pull/1683) |
| 2016-09-14 | storage_engine removed since 5.7.5 replaced by default_storage_engine… [1684](https://github.com/huginn/huginn/pull/1684) |
| 2016-09-12 | Use strong_parameters and drop protected_attributes [1679](https://github.com/huginn/huginn/pull/1679) |
| 2016-09-11 | Updated JsonPathV2 version to latest. [1674](https://github.com/huginn/huginn/pull/1674) |
| 2016-09-10 | Remove unused contact model [1680](https://github.com/huginn/huginn/pull/1680) |
| 2016-09-09 | Option to set response code for webhook agent [1676](https://github.com/huginn/huginn/pull/1676) |
| 2016-09-09 | can_enqueue? propagation detection that does not depend on Rails [1672](https://github.com/huginn/huginn/pull/1672) |
| 2016-09-08 | Add cache_response option to completable form fields [1673](https://github.com/huginn/huginn/pull/1673) |
| 2016-09-08 | Allow `TwitterUserAgent` to retry failed actions. [1645](https://github.com/huginn/huginn/pull/1645)        |
| 2016-09-06 | Update libv8 to fix build issues on OS X [1671](https://github.com/huginn/huginn/pull/1671) |
| 2016-09-06 | minor tweaks [1669](https://github.com/huginn/huginn/pull/1669) |
| 2016-09-04 | Extract service option prviders for non-standard Omniauth payloads [1655](https://github.com/huginn/huginn/pull/1655) |
| 2016-09-03 | Fix SMTP config regression when not using authentication [1663](https://github.com/huginn/huginn/pull/1663) |
| 2016-09-02 | Admin "become" method [1659](https://github.com/huginn/huginn/pull/1659) |
| 2016-08-16 | `EmailDigestAgent` now relies on received events, rather in memory. [1624](https://github.com/huginn/huginn/pull/1624) |
| 2016-08-15 | Update rails to 4.2.7.1 [1630](https://github.com/huginn/huginn/pull/1630) |
| 2016-08-15 | Handle removed events when rendering logs [1634](https://github.com/huginn/huginn/pull/1634) |
| 2016-08-09 | Docker: fix usage of ENV variables that are not in .env.example [1620](https://github.com/huginn/huginn/pull/1620) |
| 2016-08-08 | `DataOutputAgent` now limits events after ordering. [1444](https://github.com/huginn/huginn/pull/1444)      |
| 2016-08-05 | Fix dependency check for Tumblr gem [1615](https://github.com/huginn/huginn/pull/1615) |
| 2016-08-05 | Add `api_key` option to `UserLocationAgent`. [1613](https://github.com/huginn/huginn/pull/1613)             |
| 2016-07-27 | DataOutputAgent cannot create events [1608](https://github.com/huginn/huginn/pull/1608) |
| 2016-07-26 | Monkey patch faraday to fix encoding issue in URLs [1607](https://github.com/huginn/huginn/pull/1607) |
| 2016-07-25 | Add `LiquidOutputAgent`. [1587](https://github.com/huginn/huginn/pull/1587)                                 |
| 2016-07-25 | Allow `PostAgent` headers to interpolate event data. [1606](https://github.com/huginn/huginn/pull/1606)     |
| 2016-07-25 | Remove `smtp.yml` configuration file, the SMTP configuration now needs to be done via environment variables. [1595](https://github.com/huginn/huginn/pull/1595) |
| 2016-07-25 | Change `jsonpath` gem to a fork located at [https://github.com/Skarlso/jsonpathv2](https://github.com/Skarlso/jsonpathv2) [1596](https://github.com/huginn/huginn/pull/1596) |
| 2016-07-20 | Add redirection information to the `HttpStatusAgent` [1590](https://github.com/huginn/huginn/pull/1590) |
| 2016-07-15 | Add `changes_only` option to `HttpStatusAgent` which only emit events then the HTTP status changed. [1582](https://github.com/huginn/huginn/pull/1582) |
| 2016-07-09 | Add `AttributeDifferenceAgent`. [1572](https://github.com/huginn/huginn/pull/1572) |
| 2016-07-04 | Add `setMemory` function to the `JavaScriptAgent`. [1576](https://github.com/huginn/huginn/pull/1576) |
| 2016-07-01 | Allow decimal values to be shown on the `PeakDetectorAgent` graphs. [1574](https://github.com/huginn/huginn/pull/1574) |
| 2016-06-30 | Update Heroku installation documentation to match their recent change of creating empty git repositories. [1570](https://github.com/huginn/huginn/pull/1570) |
| 2016-06-24 | Docker images: Fix usage of special characters in environment configuration and passing of additional env variables. [1560](https://github.com/huginn/huginn/pull/1560) |
| 2016-06-23 | Return to Agent's Events when clicking on the Back button in the Event show page.  [1555](https://github.com/huginn/huginn/pull/1555) |
| 2016-06-23 | Allow usage of the `style` tag in E-Mail Agents [1557](https://github.com/huginn/huginn/pull/1557) |
| 2016-06-21 | Allow to create custom Agent gems and load them with `ADDITIONAL_GEMS`. [1366](https://github.com/huginn/huginn/pull/1366)<br> Look at the [huginn_agent README](https://github.com/huginn/huginn_agent/) for documentation on how to create Agent gems.<br>Currently available Agent gems:<ul><li>[HuginnNlpAgents](https://github.com/kreuzwerker/DKT.huginn_nlp_agents) - query the FREME and DKT Natural Language Processing APIs</li><li>[HuginnWebsiteMetadataAgent](https://github.com/kreuzwerker/DKT.huginn_website_metadata_agent) - Extracts schema.org microdata, embedded JSON-LD and common metadata tag attributes from HTML</li><li>[HuginnReadabilityAgent](https://github.com/kreuzwerker/DKT.huginn_readability_agent) - extracts te primary readable content of a website using the [readability](https://github.com/cantino/ruby-readability) gem</li></ul>   |
| 2016-06-20 | Allow `HttpStatusAgent` include received HTTP header value in emitted Events. [1521](https://github.com/huginn/huginn/pull/1521) |
| 2016-06-20 | Fix setting a memory key to falsy values with `this.memory(key, falsy)` in the `JavaScriptAgent`. [1551](https://github.com/huginn/huginn/pull/1551) |
| 2016-06-18 | Add `not in` comparison type to the `TriggerAgent`. [1545](https://github.com/huginn/huginn/pull/1545) |
| 2016-06-18 | Ensure the Agent memory is set when triggering a dry run from the Agent show page. [1550](https://github.com/huginn/huginn/pull/1550) |
| 2016-06-16 | Allow to set an icon for Scenarios [1427](https://github.com/huginn/huginn/pull/1427) |
| 2016-06-16 | Add `deleteKey` function to `JavascriptAgent` to delete a key from the Agent's memory. [1543](https://github.com/huginn/huginn/pull/1543) |
| 2016-06-14 | Allow the `DropboxFileUrlAgent` to emit permanent Dropbox links. [1541](https://github.com/huginn/huginn/pull/1541) |
| 2016-06-14 | Add button to enable or disable all Agents of a Scenario. [1506](https://github.com/huginn/huginn/pull/1506) |
| 2016-06-14 | Update nokogiri to 1.6.8 for security fixes. [1540](https://github.com/huginn/huginn/pull/1540) |
| 2016-06-08 | Fix multi-process Docker image on the overlay storage driver. [1537](https://github.com/huginn/huginn/pull/1537) |
| 2016-06-05 | Fix storing array/hashes in the `JavaScriptAgent`s memory. [1524](https://github.com/huginn/huginn/pull/1524) |
| 2016-05-31 | Add Agent connection status icons to Agent table. [1482](https://github.com/huginn/huginn/pull/1482) |
| 2016-05-29 | Add time tracking to `HttpStatusAgent`. [1517](https://github.com/huginn/huginn/pull/1517) |
| 2016-05-20 | Add `parse_mode` option to `TelegramAgent` to embed HTML or Markdown. [1509](https://github.com/huginn/huginn/pull/1509) |
| 2016-05-18 | Show recently received events in dry run modal. [1483](https://github.com/huginn/huginn/pull/1483) |
| 2016-05-16 | Prevent duplicate events from being generated when using DelayedJob and Postgres. [1501](https://github.com/huginn/huginn/pull/1501) |
| 2016-05-12 | Improve Agent and Scenario forms: Allow to configure the Agents event target and to jump to source/target Agent from the edit form. [1447](https://github.com/huginn/huginn/pull/1447) |
| 2016-05-10 | Add button to toggle visibility of disabled Agents. [1464](https://github.com/huginn/huginn/pull/1464) |
| 2016-05-09 | Fix usage of deprecated API version in `TwitterStreamAgent`. [1492](https://github.com/huginn/huginn/pull/1492) |
| 2016-04-30 | Make XML namespaces of `DataOutputAgent` optional. [1411](https://github.com/huginn/huginn/pull/1411) |
| 2016-04-29 | Fix internal Jobs being shown as deleted in Job Management page. [1462](https://github.com/huginn/huginn/pull/1462) |
| 2016-04-27 | Fix issue in default NGINX SSL configuration. [1455](https://github.com/huginn/huginn/pull/1455) |
| 2016-04-26 | Add `TwitterActionAgent` to retweet or favorite tweets. [#1181](https://github.com/huginn/huginn/pull/1181) |
| 2016-04-26 | Validate Agent options JSON before submitting it. [1434](https://github.com/huginn/huginn/pull/1434) |
| 2016-04-24 | Allow to delete the Scenario's Agents with it. [1446](https://github.com/huginn/huginn/pull/1446) |
| 2016-04-22 | Allow to (re)import exported Credential JSON files. [1394](https://github.com/huginn/huginn/pull/1394) |
| 2016-04-20 | Add `TwilioReceiveTextAgent`. [1418](https://github.com/huginn/huginn/pull/1418) |
| 2016-04-19 | Add Nitrous.io Quickstart button. [1428](https://github.com/huginn/huginn/pull/1428) |
| 2016-04-19 | Do not run/enqueue event propagation when a `AgentPropagateJob` is already enqueued. [1432](https://github.com/huginn/huginn/pull/1432) |
| 2016-04-19 | Fix publishing to MQTT channels with the `MqttAgent`. [1440](https://github.com/huginn/huginn/pull/1440) |
| 2016-04-16 | Pass request headers to receive_web_request. [1415](https://github.com/huginn/huginn/pull/1415) |
| 2016-04-13 | Add button to Job Management page retry all queued Jobs. [1423](https://github.com/huginn/huginn/pull/1423) |
| 2016-04-12 | Allow to configure the format of header names in Events that `PostAgent` emits. [1340](https://github.com/huginn/huginn/pull/1340) |
| 2016-04-11 | Allow to provide a custom scenario JSON for new Users via `DEFAULT_SCENARIO_FILE`. [1404](https://github.com/huginn/huginn/pull/1404) |
| 2016-04-10 | Improve docker images and tag every image with the commit SHA. [1359](https://github.com/huginn/huginn/pull/1359) |
| 2016-04-10 | Fix SMS sending in `TwilloAgent`. [1414](https://github.com/huginn/huginn/pull/1414) |
| 2016-04-05 | Simplify the log format for Dry Run. [1386](https://github.com/huginn/huginn/pull/1386) |
| 2016-04-04 | `PostAgent` allow sending arbitrary string data. [1402](https://github.com/huginn/huginn/pull/1402) |
| 2016-03-31 | Add `TelegramAgent`. [1381](https://github.com/huginn/huginn/pull/1381) |
| 2016-03-30 | Add Agent actions menu to Agent show and Agent Events page. [1374](https://github.com/huginn/huginn/pull/1374) |
| 2016-03-30 | Add round trip option to `GoogleFlightsAgent`. [1384](https://github.com/huginn/huginn/pull/1384) |
| 2016-03-30 | Ensure cloned Agents stay in the same Scenario. [1377](https://github.com/huginn/huginn/pull/1377) |
| 2016-03-27 | Allow usage of HTML table tags/attributes in E-Mail Agents. [1380](https://github.com/huginn/huginn/pull/1380) |
| 2016-03-27 | Add tabs to Dry Run result modal. [1371](https://github.com/huginn/huginn/pull/1371) |
| 2016-03-26 | Make DelayedJob logs visible when running in foreground. [1360](https://github.com/huginn/huginn/pull/1360) |
| 2016-03-26 | Add `GoogleFlightsAgent`. [1367](https://github.com/huginn/huginn/pull/1367) |
| 2016-03-22 | Add `JsonParseAgent`. [1364](https://github.com/huginn/huginn/pull/1364) |
| 2016-03-21 | Add `AftershipAgent`. [1354](https://github.com/huginn/huginn/pull/1354) |
| 2016-03-18 | Introduce concept to handle files, introduces four new agents: [1301](https://github.com/huginn/huginn/pull/1301)<ul><li>`LocalFileAgent` (source/consumer), can watch for changes of a file/directory, when schedules just emits an event for every file. Writes received event data to a local file.</li><li>`S3Agent` (source/consumer), watches an S3 bucket for changes or emits the files on interval. Writes received event data to a S3 Bucket.</li><li>`ReadFileAgent` (birdge/consumer), takes the file pointer from one of the source agents, reads the file and emits to contents so that other agents that do not yet support the file pointers can work with the data.</li><li> `CsvAgent` (consumer),parses CSV data, it can consume a file pointer or with with data supplied via the event payload. Generates CSV from received events.</li></ul> |
| 2016-03-17 | Add admin user management interface to create, edit, deactivate and delete users. [1330](https://github.com/huginn/huginn/pull/1330) |
| 2016-03-16 | Ensure the `JavaScriptAgent` uses the configured timezone. [1356](https://github.com/huginn/huginn/pull/1356) |
| 2016-03-16 | Add `age` column with default sort to prioritize new Agents in the index view. [1348](https://github.com/huginn/huginn/pull/1348) |
| 2016-03-13 | Rescue and log email sending errors. [1335](https://github.com/huginn/huginn/pull/1335) |
| 2016-03-12 | Hide the Agent's memory in Agent show page per default. [1326](https://github.com/huginn/huginn/pull/1326) |
| 2016-03-12 | Fix TwitterStreamAgent database connection in use and restart issues. [6ee094af9](https://github.com/huginn/huginn/commit/6ee094af95747f65800c9e822e5566f1c5cf0bfe) |
| 2016-03-09 | Add support for ruby `2.3.0` by ensuring the tests pass. [7f50503da](https://github.com/huginn/huginn/commit/7f50503da952522ad71da5d91256c6714ddf5edd) |
| 2016-03-08 | Add `json` liquid filter to serialize data to a JSON string. [1329](https://github.com/huginn/huginn/pull/1329) |
| 2016-03-07 | Allow specifying the content-type of send E-Mails. [1325](https://github.com/huginn/huginn/pull/1325) |
| 2016-03-06 | Add BoxcarAgent for Boxcar.io. [1323](https://github.com/huginn/huginn/pull/1323) |
| 2016-03-02 | Update Rails to `4.2.5.2`. [cf9e9bd04](https://github.com/huginn/huginn/commit/cf9e9bd0454bfc0c12fbc229dc5e0c34535605e2) |
| 2016-03-02 | Allow TwitterUserAgent to follow the users own timeline. [1321](https://github.com/huginn/huginn/pull/1321) |
| 2016-02-26 | Added TwitterFavorites Agent for following the favorites of a Twitter user. Thanks @jngai and @bigretromike! |
| 2016-02-26 | Added HttpStatusAgent for pinging web servers and returning the resulting HTTP status code. Thanks @darrencauthon! |
| 2016-02-20 | A `from` option can now be specified on email agents. (If you're using Gmail, it may still show your normal address unless you add the new address as a valid sender on the account.) |
| 2016-02-20 | Added a recommended PORT to the .env.example file. |
| 2016-02-15 | Allow usage of spring in development by setting SPRING in .env. |
| 2016-02-14 | Bug fix: missing Credential no longer 500 errors during an import. |
| 2016-02-12 | Add `no_bulk_receive!` option to ensure Events are processed individually in certain Agents. |
| 2016-02-07 | Add `http_success_codes` option to the WebsiteAgent to treat more than just 200 as success codes. |
| 2016-02-07 | Add support for writing Capybara specs. |
| 2016-02-04 | Bug fix: Fix mysql connection check for multi-process docker image. |
| 2016-02-03 | The GoogleCalendarPublishAgent now accepts Liquid in the `calendar_id` option. |
| 2016-02-01 | Fix Guard and add rack-livereload for development. |
| 2016-01-30 | Add support to the ManualEventAgent for Liquid formatting and creating multiple Events. |
| 2016-01-28 | PushbulletAgent can push to all devices. |
| 2016-01-26 | Update Rails to 4.2.5.1 for security and unify configuration files. |
| 2016-01-24 | Docker upgrades and fixes. |
| 2016-01-22 | Upgrade devise to 3.5.4 to address CVE-2015-8314. |
| 2016-01-20 | Update nokogiri for CVE-2015-7499. |
| 2016-01-20 | Add DigestAgent which collects any Events sent to it and emits them as a single event. |
| 2016-01-16 | Update celluloid and delayed_job to avoid potential memory issues. |
| 2016-01-16 | PostAgent can emit Events with the resulting data from the server. |
| 2016-01-15 | Allow Liquid formatting of the `recipients` option of email Agents. |
| 2016-01-14 | Add new block tags `regex_replace`/`regex_replace_first` to Liquid. |
| 2016-01-14 | Events received by the WebsiteAgent do not need to contain a `url` value, switching to usage of `url_from_event` instead. |
| 2016-01-14 | Liquid block tag `regex_replace` and `regex_replace_first` added. |
| 2016-01-12 | WebhookAgent supports reCAPTCHA. |
| 2016-01-08 | Remove schema.rb from git. |
| 2016-01-03 | Add itunes namespace to DataOutputAgent. |
| 2015-12-26 | Allow multiple users to import the same Scenario. |
| 2015-12-26 | WebsiteAgent can accept a `data_from_event` Liquid template instead of a URL. |
| 2015-12-19 | Update nokogiri to 1.6.7.1 because of security CVEs. |
| 2015-12-10 | Bug fix: Do not try to load .env file on Heroku. |
| 2015-12-08 | Export Agents in GUID order in Scenarios. |
| 2015-11-25 | Update to newest uglifier and nokogiri gems due to security alerts. |
| 2015-11-14 | Bug fix: WebsiteAgent handles unicode URLs better. |
| 2015-11-12 | Bug fix: fix a memory leak caused by starting a new LongRunnable::Worker when the old one is still restarting. |
| 2015-11-11 | EventFormattinghAgent can be dry run. |
| 2015-11-08 | Added media namespace to DataOutputAgent output, supporting 'media:content' nodes. |
| 2015-11-05 | Bug fix: CommanderAgent can now be manually run correctly. |
| 2015-11-04 | DataOutputAgent can push to PubSubHubbub hubs with `push_hubs` option. |
| 2015-10-31 | DelayAgent `max_emitted_events` option added to limit the number of events which should be created. |
| 2015-10-30 | TumblrPublishAgent reblog `post_type` added. |
| 2015-10-28 | TumblrPublishAgent emits the created post. |
| 2015-10-27 | WebhookAgent can have a custom `response` message. |
| 2015-10-27 | `DIAGRAM_DEFAULT_LAYOUT` option added to select Graphviz layout. |
| 2015-10-27 | ShellCommandAgent has new `suppress_on_failure` and `suppress_on_empty_output` options. |
| 2015-10-24 | TwitterStream does not complain when not configured. |
| 2015-10-23 | Bug fix: RSSAgent now sorts correctly with `events_order`. |
| 2015-10-22 | Bug fix: BeeperAgent added to push messages to the Beeper mobile app. |
| 2015-10-20 | WebsiteAgent unwraps cdata sections in XML. |
| 2015-10-20 | `force_stop` command added to production.rake. |
| 2015-10-18 | Bug fix: CommanderAgent can now control any other Agent type. |
| 2015-10-17 | TwitterSearchAgent added for running period Twitter searches. |
| 2015-10-17 | GapDetectorAgent added to alert when no data has been seen in a certain period of time. |
| 2015-10-12 | Slack agent supports attachments. |
| 2015-10-09 | The TriggerAgent can be asked to match on fewer then all match groups. |
| 2015-10-04 | Add DelayAgent for buffering incoming Events |
| 2015-10-03 | Add SSL verification options to smtp.yml |
| 2015-10-03 | Better handling of 'Back' links in the UI. |
| 2015-09-22 | Comprehensive EvernoteAgent added |
| 2015-09-13 | JavaScriptAgent can access and set Credentials. |
| 2015-09-09 | Add AgentRunner and LongRunnable to support long running agents. |
| 2015-09-08 | Allow `url_from_event` in the WebsiteAgent to be an Array |
| 2015-09-07 | Enable `strict: false` in database.yml |
| 2015-09-02 | WebRequestConcern Agents automatically decode gzip/inflate encodings. |
| 2015-09-01 | WebhookAgent can configure allowed verbs (GET, POST, PUT, ...) for incoming requests. |
| 2015-08-21 | PostAgent supports "xml" as `content_type`. |
| 2015-08-03 | Dry Run allows user to input an event payload. |
| 2015-08-01 | Huginn now requires Ruby >=2.0 to run. |
| 2015-07-30 | RssAgent can configure the order of events created via `events_order`. |
| 2015-07-29 | WebsiteAgent can configure the order of events created via `events_order`. |
| 2015-07-29 | DataOutputAgent can configure the order of events in the output via `events_order`. |
| 2015-07-20 | Control Links (used by the SchedularAgent) are correctly exported in Scenarios. |
| 2015-07-20 | keep\_events\_for was moved from days to seconds; Scenarios have a schema verison. |
| 2015-07-08 | DataOutputAgent supports feed icon, and a new template variable `events`. |
| 2015-07-01 | DeDuplicationAgent properly handles destruction of memory. |
| 2015-06-26 | Add `max_events_per_run` to RssAgent. |
| 2015-06-19 | Add `url_from_event` to WebsiteAgent. |
| 2015-06-17 | RssAgent emits events for new feed items in chronological order. |
| 2015-06-17 | Liquid filter `unescape` added. |
| 2015-06-17 | Liquid filter `regex_replace` and `regex_replace_first` added, with escape sequence support. |
| 2015-06-15 | Liquid filter `uri_expand` added. |
| 2015-06-13 | Liquid templating engine is upgraded to version 3. |
| 2015-06-12 | RSSAgent can now accept an array of URLs. |
| 2015-06-08 | WebsiteAgent includes a `use_namespaces` option to enable XML namespaces. |
| 2015-05-27 | Validation warns user if they have not provided a `path` when using JSONPath in WebsiteAgent. |
| 2015-05-24 | Show Agents' name and user in the jobs panel. |
| 2015-05-19 | Add "Dry Run" to the action menu. |
| 2015-05-23 | JavaScriptAgent has dry run and inline syntax highlighting JavaScript and CoffeeScript. |
| 2015-05-11 | Make delayed\_job sleep\_delay and max\_run\_time .env configurable. |
| 2015-05-09 | Add 'unescapeHTML' functionality to the javascript agent. |
| 2015-05-03 | Use ActiveJobs interface.  |
| 2015-04-28 | Adds Wunderlist agent. |
| 2015-04-25 | Allow user to clear memory of an agent. |
| 2015-04-25 | Allow WebsiteAgent to unzip compressed JSON. |
| 2015-04-12 | Allow the webhook agent to loop over returned results if the payload\_path points to an array. |
| 2015-03-27 | Add wit.ai Agent. |
| 2015-03-24 | CloudFoundry integration. |
| 2015-03-20 | Upgrade to Rails 4.2. |
| 2015-03-17 | Add new "Dry Run" feature for some Agents. |
| 2015-02-26 | Update to PushBullet API version 2. |
| 2015-02-22 | Allow Agents to request immediate propagation of Events. |
| 2015-02-18 | Convert \n to actual line breaks after interpolating liquid and add `line_break_tag`. |
| 2015-02-06 | Allow UserLocationAgent to accept `min_distance` to require a certain distance traveled. |
| 2015-02-01 | Allow a `body` key to be provided to set email body in the EmailAgent. |
| 2015-01-21 | Allow custom icon for Slack webhooks. |
| 2015-01-20 | Add `max_accuracy` to UserLocationAgent. |
| 2015-01-19 | WebRequestConcern Agents can supply `disable_ssl_verification` to disable ssl verification. |
| 2015-01-13 | Docker image updated. |
| 2015-01-08 | Allow toggling of accuracy when displaying locations in the UserLocationAgent map. |
| 2014-12-26 | Do not try to monkey patch the mysql adapter on heroku |
| 2014-12-07 | Update Rails to 4.1.8 |
| 2014-12-03 | Access sites with invalid SSL |
| 2014-11-22 | Make the website agent support merge events |
| 2014-11-08 | Added DeDuplicationAgent |
| 2014-11-05 | Made latlng accessible to liquid |
| 2014-11-04 | Enable AgentLog to handle a message with invalid byte sequences; upgrade slack-notifier to 1.0.0; use webhook URLs instead of tokens. |
| 2014-11-02 | Fixes WorkerStatusController for postgresql; updated rails to 4.1.7; added a PDF info agent; commander agent can configure other Agents. |
| 2014-11-01 | Fixes postgres and DST related spec issues |
| 2014-10-27 | RSSAgent: Include `url` in addition to `urls` in each event. |
| 2014-10-23 | Assume an uploaded scenario file (JSON) is encoded in UTF-8 |
| 2014-10-20 | Made weather agent dependent on user location |
| 2014-10-16 | Make event-indicator a link to the events page, with new events highlighted |
| 2014-10-15 | Add dropbox agent to emit urls for the given paths |
| 2014-10-14 | Upgrade Devise to 3.4.0; mqttAgent: Ignore a retained message previously received |
| 2014-10-12 | Add a button to view full error logs; allow longer than 2000 characters |
| 2014-10-10 | Dropbox watch agent |
| 2014-10-09 | Make the scheduler frequency tunable via ENV; add CommanderAgent, which controls other agents on a schedule or incoming event; disable the CSRF warning in WebRequestsController. |
| 2014-10-05 | OpenShift deployment |
| 2014-10-01 | Migrate to Rspec3 |
| 2014-09-29 | Refactor OmniAuth integration |
| 2014-09-25 | TumblrPublishAgent |
| 2014-09-24 | Refactor OmniAuth configuration and fix it with 37Signals; introduce FontAwesome; enable download of user credentials; improve docs for ForecastIO in WeatherAgent. |
| 2014-09-22 | Improvements to bin/setup_heroku |
| 2014-09-21 | Reduce gems to save RAM |
| 2014-09-17 | Give user an option to drop pending events when enabling an agent. |
| 2014-09-16 | Improvements to UserLocationAgent |
| 2014-09-14 | Allow some agents to be configured via HTML forms rather then JSON. |
| 2014-09-13 | Calculate IDs in RssAgent if none are available. |
| 2014-09-12 | Make tables sortable by most columns. |
| 2014-09-08 | SchedulerAgent added, allowing granular control of Agent schedules.  Agents can now control other Agents via `ControlLinks`. <br>Liquid filter `to_uri` added. |
| 2014-09-07 | Optional delayed\_job\_web replaced by a custom UI for managing failed and queued jobs. |
| 2014-09-06 | Agent's `last_event_at` is now updated only on Event creation, not on updates. |
| 2014-09-04 | Spring, an application preloader intergated with Rails 4.1, has been added. |
| 2014-09-03 | Liquid interpolation in the WebsiteAgent now has a `_response_` variable available. |
| 2014-08-31 | Fix a bug where AgentLogs errored after a referenced Event was deleted. <br> HumanTaskAgent can emit separate events for each answer. |
| 2014-08-30 | Set charset/collation properly for each text column if using MySQL. <br> One-click "Deploy to Heroku" button added in README. |
| 2014-08-28 | Liquid filter `to_xpath` added, which quotes a string for use in XPath expression. |
| 2014-08-26 | Transition to new Services model for managing external authorization with omniauth. |
| 2014-08-21 | WebsiteAgent has a new `text` parser type. <br> Scenario tags have a customizable foreground and background color. <br> HTML is sanitized and supported in emails. |
| 2014-08-20 | Support for markdown in Scenario descriptions added. |
| 2014-08-17 | TwitterStream no longer tries to run disabled Agents.  Sleep and thread bugs fixed in the EM code. |
| 2014-08-13 | `created_at` added as an available Liquid variable. <br> Enable Graphviz on Heroku. |
| 2014-08-12 | Add an environment variable (`DEFAULT_HTTP_USER_AGENT`) to set a global default User-Agent value. <br> Hover menu to the "Agents" nav link added. |
| 2014-08-09 | ChangeDetectorAgent added. |
| 2014-08-08 | Make PostAgent use WebRequestConcern, adding options for Basic Auth and User-Agent. |
| 2014-08-05 | Use 'net-ftp-list' gem to parse ftp directory listing. |
| 2014-08-01 | Adding a badge to each Agent node in a diagram. |
| 2014-07-31 | Allow HipchatAgent to use a shared Credential. |
| 2014-07-29 | The upstream Agent is now available in the EventFormattingAgent in Liquid via the `agent` key. <br> The WebsiteAgent is now much more powerful, supporting full XPath evaluations in extractions. |
| 2014-07-26 | Easy Heroku deployment added and document in the wiki! |
| 2014-07-25 | Simple RSSAgent added for parsing RSS feeds (the WebsiteAgent has always been able to do this, but this new Agent is simpler). <br> Nicer Agent diagrams. |
| 2014-07-20 | Email Agents can send to more than one recipient using the new `recipients` array. |
| 2014-06-29 | PostAgent can send more HTTP verbs, use both json and html form encoding, and merge event payloads. |
| 2014-06-18 | Scenarios added, allowing Agents to be grouped, imported, and exported. <br> `interpolated_options` added so that most Agent options can contain Liquid markup. |
| 2014-06-12 | XML namespaces are ignored by the WebsiteAgent when evaluating XPath. |
| 2014-06-09 | User edit form split and cleaned up. |
| 2014-06-08 | Upgraded to Rails 4.1.1. |
| 2014-06-05 | MQTTAgent added. |
| 2014-06-01 | SlackAgent added. <br> Liquid tag for accessing Credentials added. <br> Requests to /worker\_status  no longer spam the log. <br> GoogleCalendarAgent added. |
| 2014-05-19 | ImapFolderAgent added. |
| 2014-05-11 | Combine some of the Foreman processes into threads for lower memory usage. |
| 2014-05-06 | Agents can be disabled or enabled. |
| 2014-05-05 | JiraAgent added. |
| 2014-05-03 | If you're using Capistrano, `cap sync:db:down` now works correctly to pull your production DB to your local environment. |
| 2014-05-01 | Upgrade to Bootstrap 3.1.1 |
| 2014-04-20 | Tons of new additions! FtpsiteAgent; WebsiteAgent has xpath, multiple URL, and encoding support; regexp extractions in EventFormattingAgent; PostAgent takes default params and headers, and can make GET requests; local Graphviz support; ShellCommandAgent; BasecampAgent; HipchatAgent; and lots of bug fixes! |
| 2014-04-10 | WebHooksController has been renamed to WebRequestsController and all HTTP verbs are now accepted and passed through to Agents' #receive\_web\_request method. The new DataOutputAgent returns JSON or RSS feeds of incoming Events via external web request.  [Documentation is on the wiki.](https://github.com/huginn/huginn/wiki/Creating-a-new-agent#receiving-web-requests). |
| 2014-01-02 | Agents now have an optional keep\_events\_for option that is propagated to created events' expires\_at field, and they update their events' expires\_at fields on change. |
| 2014-01-01 | Remove symbolization of memory, options, and payloads; convert memory, options, and payloads to JSON from YAML.  Migration will perform conversion and adjust tables to be UTF-8.  Recommend making a DB backup before migrating. |
| 2013-11-06 | PeakDetectorAgent now uses `window_duration_in_days` and `min_peak_spacing_in_days`.  Additionally, peaks trigger when the time series rises over the standard deviation multiple, not after it starts to fall. |
| 2013-06-29 | Removed rails\_admin because it was causing deployment issues. Better to have people install their favorite admin tool if they want one. |
| 2013-06    | A number of new agents have been contributed, including interfaces to Weibo, Twitter, and Twilio, as well as Agents for translation, sentiment analysis, and for posting and receiving webhooks. |
| 2013-03-24 | Refactored loading of Agents for `check` and `receive` to use ids instead of full objects.  This should fix the too-large delayed\_job issues.  Added `system_timer` and `fastercsv` to the Gemfile for the Ruby 1.8 platform. |
| 2013-03-18 | Added Wiki page about the [Agent API](https://github.com/huginn/huginn/wiki/Creating-a-new-agent). |
| 2013-03-17 | Switched to JSONPath for defining paths through JSON structures.  The WebsiteAgent can now scrape and parse JSON. |
