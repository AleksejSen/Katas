# Learn: Database Tier

The ideas behind this kata. The task is in [README.md](README.md).

## Concepts

- **Tiers:** separating the *web tier* (handles traffic) from the *data tier* (stores data) is the first step in chapter 1. The tiers have different needs: web servers need CPU and are easy to replace, while database servers need fast disks and RAM, and their data must never be lost. Once they are split, each one can be scaled on its own.
- **Stateless web tier:** after this kata, a web container holds nothing that matters. You can delete it and start a new one, as `verify.sh` does, and nothing is lost. That property is what makes adding more web servers possible (A03, A04). State lives in the data tier.
- **Relational vs. non-relational:** the book's rule of thumb is to start with a relational database (Postgres, MySQL), which has 40+ years of tooling, transactions and joins. Choose a NoSQL store when you need very low latency, have unstructured data, only serialize and deserialize data, or must store a huge amount of data. Postgres covers most systems for a long time.
- **Service discovery with DNS:** Docker runs a DNS server for each user-defined network. The service name `db` resolves to the database container's IP. In the cloud, the same job is done by a DNS name like `mydb.xyz.rds.amazonaws.com`, never by a hard-coded IP.
- **Startup order and readiness:** "container started" is not "database ready". Postgres needs a few seconds to initialize. `depends_on` only orders the start. With `condition: service_healthy`, Compose waits for the healthcheck to pass. Real systems also need the app to *retry*, because the database can restart at any time, not only at boot. This app answers `503` and tries again on the next request.
- **Network segmentation:** `ports:` publishes a container port on the *host*, which opens it to the outside world. A database should only be reachable from the app servers. Putting it on a separate `backend` network with no published ports is the Compose version of a private subnet plus a firewall rule. Track N (networking) builds the same thing by hand.
- **Connections are expensive:** each Postgres connection is a separate OS process on the server (about 5–10 MB of RAM), and the default `max_connections` is 100. An app that connects once per request, like this one, will run out under load. The fix is a connection pool (in the app, or PgBouncer in front of the database).

## Questions to answer in NOTES.md

1. In step 13, `/` kept working while `/visits` failed. What does that say about how failures spread between tiers?
2. Why is it a bad idea to publish 5432 to the host "just for debugging"?
3. Run the A01 load test against `/visits` again. Is Postgres faster or slower than SQLite for a single server? Why might it still be the better choice?
4. What would you need to change to run the database on another machine?

## Commands

### `psql`

The Postgres command-line client. Useful meta-commands: `\l` list databases, `\dt` list tables, `\d visits` describe a table, `\x` toggle expanded output, `\q` quit.

```bash
docker compose exec db psql -U app -d app
docker compose exec db psql -U app -d app -c "select count(*) from visits"
```

### `pg_stat_activity`

A system view with one row per connection: who is connected, from where, the current query and its state (`active`, `idle`, `idle in transaction`). It is the first place to look when the database is slow or out of connections.

### `pg_isready`

Exits with 0 when the server accepts connections. It is made for healthchecks and scripts.

### Postgres settings with `-c`

Any `postgresql.conf` setting can be passed on the command line: `postgres -c log_connections=on -c log_min_duration_statement=100` logs every connection and every query that is slower than 100 ms.
