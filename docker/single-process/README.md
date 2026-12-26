Docker image for Huginn using the production environment and separate container for every process
=================================================

This image runs a linkable [Huginn](https://github.com/huginn/huginn) instance.

It was inspired by the [official docker container for huginn](https://hub.docker.com/r/huginn/huginn)

The scripts/init script generates a .env file containing the variables as passed as per normal Huginn documentation.
The same environment variables that would be used for Heroku PaaS deployment are used by this script.

The scripts/init script is aware of mysql and postgres linked containers (legacy `--link`) through the environment variables:

    MYSQL_PORT_3306_TCP_ADDR
    MYSQL_PORT_3306_TCP_PORT

and

    POSTGRES_PORT_5432_TCP_ADDR
    POSTGRES_PORT_5432_TCP_PORT

Its recommended to use an image that allows you to create a database via environmental variables at docker run, like `postgresql` or `mysql`, so the db is populated when this script runs.

Additionally, the database variables may be overridden from the above as per the standard Huginn documentation:

    DATABASE_ADAPTER #(must be either 'postgresql' or 'mysql2')
    DATABASE_HOST
    DATABASE_PORT

If your database user does not have the permission to create the Huginn database please make sure it exists and set the `DO_NOT_CREATE_DATABASE` environment variable.

This script will run database migrations (rake db:migrate) which should be idempotent.

The Rails secret is taken from the environment variable ``APP_SECRET_TOKEN``.  If it is not set, a random one is generated when the container starts, which invalidates existing sessions whenever the container is recreated.  To keep sessions across restarts, set it to a random value of your own, e.g. the output of ``openssl rand -hex 64``.

It will also seed the database (rake db:seed) unless this is defined:

    DO_NOT_SEED

This same seeding initially defines the "admin" user as per the standard Huginn documentation.
You can customize the admin account name and password with the environment variables ``SEED_USERNAME`` and ``SEED_PASSWORD``.
If ``SEED_PASSWORD`` is not set, a random password is generated and printed once in the container log; note it down.

If you do not wish to have the default 6 agents, you will want to set the above environment variable after your initially deploy, otherwise they will be added automatically the next time a container pointing at the database is spun up.

The CMD launches Huginn via the scripts/init script. This may become the ENTRYPOINT later.  It does take under a minute for Huginn to come up.  Use environmental variables that match your DB's creds to ensure it works.

## Usage

Simple startup using docker compose (you need to daemonize with `-d` to persist the data):

    cd docker/single-process
    docker-compose up

The Compose setup uses MySQL 8.4 LTS.  Before upgrading an existing MySQL 8.0 volume, back it up and run the [MySQL Upgrade Checker](https://dev.mysql.com/doc/mysql-shell/8.4/en/mysql-shell-utilities-upgrade.html).  Convert accounts used by Huginn or administrators using `mysql_native_password` to `caching_sha2_password` while 8.0 is still running; MySQL 8.4 disables the old plugin by default.  Then cleanly stop the old server:

    cd docker/single-process
    docker-compose stop web threaded
    docker-compose exec mysql sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" -e "SET GLOBAL innodb_fast_shutdown = 0"'
    docker-compose stop mysql
    docker-compose pull mysql mysqldata
    docker-compose up -d

Run this while the old MySQL 8.0 container is still available.  MySQL 8.4 upgrades the data directory on startup.  To roll back, restore the backup into the previous 8.0 image; do not start 8.0 against an upgraded volume.

MySQL 5.7 volumes must first be upgraded using `mysql:8.0`.  Set both `mysql` and `mysqldata` images to `mysql:8.0`, perform a clean shutdown of 5.7 with `innodb_fast_shutdown = 0`, and start 8.0 to complete that upgrade.  Then follow the 8.0-to-8.4 procedure above.  Never start 8.4 directly against a 5.7 volume.

or if you like to use PostgreSQL:

    docker-compose -f postgresql.yml up

### Upgrading PostgreSQL

The PostgreSQL Compose file used to pin `postgres:9.5` and now uses `postgres:18`.  PostgreSQL cannot start a newer major version on an older data directory, so an existing installation has to be dumped with the old server and restored into the new one.  With the old image still in your copy of `postgresql.yml`:

    cd docker/single-process
    docker-compose -f postgresql.yml stop web threaded
    docker-compose -f postgresql.yml exec -T postgres pg_dump -U huginn huginn > huginn.sql
    docker-compose -f postgresql.yml stop postgres
    docker-compose -f postgresql.yml rm -v postgres postgresdata

Now change both `postgres` and `postgresdata` images to `postgres:18`, start the new server, and load the dump into the database that the container creates on first start:

    docker-compose -f postgresql.yml up -d postgres
    docker-compose -f postgresql.yml exec -T postgres psql -U huginn -d huginn < huginn.sql
    docker-compose -f postgresql.yml up -d

`rm -v` deletes the old data directory, so make sure `huginn.sql` is complete before running it, and keep it until Huginn has been verified against the new server.  To roll back, put `postgres:9.5` back in the file and restore the same dump into it.

Manual startup with a MySQL container on a user-defined network (Docker's `--link` option is deprecated). Huginn finds the database through `DATABASE_ADAPTER` and `DATABASE_HOST`:

    docker network create huginn

    docker run --name huginn_mysql \
        --network huginn \
        -e MYSQL_DATABASE=huginn \
        -e MYSQL_USER=huginn \
        -e MYSQL_PASSWORD=somethingsecret \
        -e MYSQL_ROOT_PASSWORD=somethingevenmoresecret \
        mysql:8.4

    docker run --rm --name huginn_web \
        --network huginn \
        -e DATABASE_ADAPTER=mysql2 \
        -e DATABASE_HOST=huginn_mysql \
        -p 3000:3000 \
        -e DATABASE_NAME=huginn \
        -e DATABASE_USERNAME=huginn \
        -e DATABASE_PASSWORD=somethingsecret \
        ghcr.io/huginn/huginn-single-process

    docker run --rm --name huginn_threaded \
        --network huginn \
        -e DATABASE_ADAPTER=mysql2 \
        -e DATABASE_HOST=huginn_mysql \
        -e DATABASE_NAME=huginn \
        -e DATABASE_USERNAME=huginn \
        -e DATABASE_PASSWORD=somethingsecret \
        ghcr.io/huginn/huginn-single-process /scripts/init bin/threaded.rb

or alternatively:

    docker run --rm --name huginn_threaded \
        --network huginn \
        -e DATABASE_ADAPTER=mysql2 \
        -e DATABASE_HOST=huginn_mysql \
        -e DATABASE_NAME=huginn \
        -e DATABASE_USERNAME=huginn \
        -e DATABASE_PASSWORD=somethingsecret \
        -e WORKER_CMD='bin/threaded.rb' \
        ghcr.io/huginn/huginn-single-process

## Restricting outbound requests

Both images bundle [Smokescreen](https://github.com/stripe/smokescreen), an egress proxy that refuses connections to private, loopback and link-local addresses.  Set `ENABLE_SMOKESCREEN=true` to start it inside the container and route all outbound HTTP(S) requests made by Agents through it; `OUTBOUND_PROXY` is then set to `http://127.0.0.1:4750` automatically unless already configured.  Use this on instances where untrusted users can create Agents.  Internal services that Agents legitimately need can be allowed with `SMOKESCREEN_OPTS`, e.g. `SMOKESCREEN_OPTS=--allow-address=intranet.example.com:443`.  See [doc/manual/outbound-requests.md](../../doc/manual/outbound-requests.md) for details and limitations.

On trusted-user instances, set `START_SMOKESCREEN=true` instead, leaving `ENABLE_SMOKESCREEN` and `OUTBOUND_PROXY` unset, to start Smokescreen without forcing its use.  This defaults `AGENT_PROXY` to `http://127.0.0.1:4750` unless already configured.  Supported Agents can opt in with `"use_agent_proxy": true`; other requests retain their normal routing.  This lets trusted users protect Agents that process event-derived URLs from unintended internal-resource access.  Set this on both web and worker containers.  `OUTBOUND_PROXY`, when set, always enforces its proxy regardless of these opt-in settings.

## Environment Variables

Other Huginn [12factored](https://12factor.net/) environment variables of note are generated and put into the .env file as per Huginn documentation. All variables of the [.env.example](https://github.com/huginn/huginn/blob/master/.env.example) can be used to override the defaults which a read from the current `.env.example`.

For variables in the .env.example that are commented out, the default is to not include that variable in the generated .env file.

In newer versions of Docker you are able to pass your own .env file in to the container with the `--env-file` parameter.

## Building on your own

You don't need to do this on your own, but if you really want run this command in the Huginn root directory:

    docker build --rm=true --tag={yourname}/huginn -f docker/single-process/Dockerfile .

## Source

The source is [available on GitHub](https://github.com/huginn/huginn/tree/master/docker/single-process).

Please feel free to submit pull requests and/or fork at your leisure.
