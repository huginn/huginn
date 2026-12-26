Huginn for docker with multiple container linkage
=================================================

This image runs a linkable [Huginn](https://github.com/huginn/huginn) instance.

There is an automated build repository on docker hub for [huginn/huginn](https://hub.docker.com/r/huginn/huginn).

This was patterned after [sameersbn/gitlab](https://hub.docker.com/r/sameersbn/gitlab) by [ianblenke/huginn](http://github.com/ianblenke/huginn), and imported here for official generation of a docker hub auto-build image.

The scripts/init script generates a .env file containing the variables as passed as per normal Huginn documentation.
The same environment variables that would be used for Heroku PaaS deployment are used by this script.

It is possible to use a separate mysql/mariadb/postgres container for the database. If you do not use a separate database container, a built-in mysql database will be started. There is an exported docker volume of `/var/lib/mysql` to allow persistence of that mysql database. Please be aware that to improve security, newer versions of this docker image do not run the processes as root. If the permissions of the mounted volume are not correct (777 / chown 1001), mysql can not be started. There are no permission environment variables (GUID/PUID) for this image.

__NOTE:__ If you do not export the volume, or use a separate database container, you cannot update Huginn without losing your data.

The scripts/init script is aware of mysql and postgres linked containers (legacy `--link`) through the environment variables:

    MYSQL_PORT_3306_TCP_ADDR
    MYSQL_PORT_3306_TCP_PORT

and

    POSTGRES_PORT_5432_TCP_ADDR
    POSTGRES_PORT_5432_TCP_PORT

It is recommended to use an image that allows you to create a database via environmental variables at docker run, so the db is populated when this script runs. The offical images of the mentioned databases all support this.

Additionally, the database variables may be overridden from the above as per the standard Huginn documentation:

    DATABASE_ADAPTER #(must be either 'postgresql' or 'mysql2')
    DATABASE_HOST
    DATABASE_PORT

When connecting to an external database and your user does not have the permission to create the Huginn database please make sure it exists and set the `DO_NOT_CREATE_DATABASE` environment variable.

This script will run database migrations (rake db:migrate) which should be idempotent.

The Rails secret is taken from the environment variable ``APP_SECRET_TOKEN``.  If it is not set, a random one is generated when the container starts, which invalidates existing sessions whenever the container is recreated.  To keep sessions across restarts, set it to a random value of your own, e.g. the output of ``openssl rand -hex 64``.

It will also seed the database (rake db:seed) unless this is defined:

    DO_NOT_SEED

This same seeding initially defines the "admin" user as per the standard Huginn documentation.
You can customize the admin account name and password with the environment variables ``SEED_USERNAME`` and ``SEED_PASSWORD``.
If ``SEED_PASSWORD`` is not set, a random password is generated and printed once in the container log; note it down.

If you do not wish to have the default 6 agents, you will want to set the above environment variable after your initially deploy, otherwise they will be added automatically the next time a container pointing at the database is spun up.

The CMD launches Huginn via the scripts/init script. This may become the ENTRYPOINT later.  It does take under a minute for Huginn to come up.  Use environmental variables that match your DB's creds to ensure it works.

## Health check

Docker reports this container as healthy once Huginn's web server responds at its configured bind address and port.

## Usage

Simple stand-alone usage (use only for testing/evaluation as it can not be updated without losing data):

    docker run -it -p 3000:3000 ghcr.io/huginn/huginn

Use a volume to export the data of the internal mysql server:

    docker run --rm -it -p 3000:3000 -v /home/huginn/mysql-data:/var/lib/mysql ghcr.io/huginn/huginn

Docker's `--link` option is deprecated. Instead, put the containers on a user-defined network, where they reach each other by container name, and tell Huginn where the database is with `DATABASE_ADAPTER` and `DATABASE_HOST`. (Setting only `HUGINN_DATABASE_HOST` is not enough: without a link or `DATABASE_ADAPTER`, the image starts its built-in mysql.)

To use another mysql container, for example:

    docker network create huginn

    docker run --name huginn_mysql \
        --network huginn \
        -e MYSQL_DATABASE=huginn \
        -e MYSQL_USER=huginn \
        -e MYSQL_PASSWORD=somethingsecret \
        -e MYSQL_ROOT_PASSWORD=somethingevenmoresecret \
        mysql:8.4

    docker run --rm --name huginn \
        --network huginn \
        -e DATABASE_ADAPTER=mysql2 \
        -e DATABASE_HOST=huginn_mysql \
        -p 3000:3000 \
        -e HUGINN_DATABASE_NAME=huginn \
        -e HUGINN_DATABASE_USERNAME=huginn \
        -e HUGINN_DATABASE_PASSWORD=somethingsecret \
        ghcr.io/huginn/huginn

To use a postgres container (with the `huginn` network from above):

    docker run --name huginn_postgres \
        --network huginn \
        -e POSTGRES_PASSWORD=mysecretpassword \
        -e POSTGRES_USER=huginn -d postgres

    docker run --rm --name huginn \
        --network huginn \
        -e DATABASE_ADAPTER=postgresql \
        -e DATABASE_HOST=huginn_postgres \
        -p 3000:3000 \
        -e HUGINN_DATABASE_USERNAME=huginn \
        -e HUGINN_DATABASE_PASSWORD=mysecretpassword \
        -e HUGINN_DATABASE_ADAPTER=postgresql \
        ghcr.io/huginn/huginn

To use a separate, non-linked mysql container:

    docker run --rm --name huginn \
        -p 3000:3000 \
        -e HUGINN_DATABASE_NAME=huginn \
        -e HUGINN_DATABASE_USERNAME=huginn \
        -e HUGINN_DATABASE_PASSWORD=mysecretpassword \
        -e HUGINN_DATABASE_HOST=myname.mydomain \
        -e HUGINN_DATABASE_PORT=3306
        ghcr.io/huginn/huginn

The `docker/multi-process` folder also has a `develop.yml` Compose file that allows for a sample database setup with a data volume container:

    cd docker/multi-process
    docker-compose -f develop.yml up

The Compose setup uses MySQL 8.4 LTS.  Before upgrading an existing MySQL 8.0 volume, back it up and run the [MySQL Upgrade Checker](https://dev.mysql.com/doc/mysql-shell/8.4/en/mysql-shell-utilities-upgrade.html).  Convert accounts used by Huginn or administrators using `mysql_native_password` to `caching_sha2_password` while 8.0 is still running; MySQL 8.4 disables the old plugin by default.  Then cleanly stop the old server:

    cd docker/multi-process
    docker-compose -f develop.yml stop web
    docker-compose -f develop.yml exec mysql sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" -e "SET GLOBAL innodb_fast_shutdown = 0"'
    docker-compose -f develop.yml stop mysql
    docker-compose -f develop.yml pull mysql mysqldata
    docker-compose -f develop.yml up -d

Run this while the old MySQL 8.0 container is still available.  MySQL 8.4 upgrades the data directory on startup.  To roll back, restore the backup into the previous 8.0 image; do not start 8.0 against an upgraded volume.

MySQL 5.7 volumes must first be upgraded using `mysql:8.0`.  Set both `mysql` and `mysqldata` images to `mysql:8.0`, perform a clean shutdown of 5.7 with `innodb_fast_shutdown = 0`, and start 8.0 to complete that upgrade.  Then follow the 8.0-to-8.4 procedure above.  Never start 8.4 directly against a 5.7 volume.

### Upgrading the built-in database

The built-in server also uses MySQL 8.4 LTS on both amd64 and arm64.  Back up `/var/lib/mysql` and retain the previous Huginn image before upgrading.  Run the upgrade checker against the running 8.0 server, then stop Huginn's workers and web process, set `innodb_fast_shutdown = 0`, and shut down MySQL cleanly before replacing the container.  Startup migrates the local root account to `caching_sha2_password`; migrate any additional accounts before the upgrade.  If rollback is needed, restore the backup and use the previous image.

The new image refuses MySQL 5.7 data before starting the server.  Use the previous Huginn image containing MySQL 8.0 to complete the 5.7-to-8.0 upgrade first, then follow the procedure above.  Run that intermediate recovery step on amd64: the previous image's MySQL 5.7 rescue binary is not available for arm64.

## Restricting outbound requests

Both images bundle [Smokescreen](https://github.com/stripe/smokescreen), an egress proxy that refuses connections to private, loopback and link-local addresses.  Set `ENABLE_SMOKESCREEN=true` to start it inside the container and route all outbound HTTP(S) requests made by Agents through it; `OUTBOUND_PROXY` is then set to `http://127.0.0.1:4750` automatically unless already configured.  Use this on instances where untrusted users can create Agents.  Internal services that Agents legitimately need can be allowed with `SMOKESCREEN_OPTS`, e.g. `SMOKESCREEN_OPTS=--allow-address=intranet.example.com:443`.  See [doc/manual/outbound-requests.md](../../doc/manual/outbound-requests.md) for details and limitations.

On trusted-user instances, set `START_SMOKESCREEN=true` instead, leaving `ENABLE_SMOKESCREEN` and `OUTBOUND_PROXY` unset, to start Smokescreen without forcing its use.  This defaults `AGENT_PROXY` to `http://127.0.0.1:4750` unless already configured.  Supported Agents can opt in with `"use_agent_proxy": true`; other requests retain their normal routing.  This lets trusted users protect Agents that process event-derived URLs from unintended internal-resource access.  `OUTBOUND_PROXY`, when set, always enforces its proxy regardless of these opt-in settings.

## Environment Variables

Other Huginn [12factored](https://12factor.net/) environment variables of note are generated and put into the .env file as per Huginn documentation. All variables of the [.env.example](https://github.com/huginn/huginn/blob/master/.env.example) can be used to override the defaults which a read from the current `.env.example`.

For variables in the .env.example that are commented out, the default is to not include that variable in the generated .env file.

In newer versions of Docker you are able to pass your own .env file in to the container with the `--env-file` parameter.

## Building on your own

You don't need to do this on your own, because there is an [automated build](https://hub.docker.com/r/huginn/huginn/) for this repository, but if you really want run this command in the Huginn root directory:

    docker build --rm=true --tag={yourname}/huginn -f docker/multi-process/Dockerfile .

## Source

The source is [available on GitHub](https://github.com/huginn/huginn/tree/master/docker/multi-process).

Please feel free to submit pull requests and/or fork at your leisure.
