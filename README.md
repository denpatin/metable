# Metable

No-code builder for relational data on Rails. A company registers, creates projects and invites people. Managers describe things and their details in plain words, compose pages from blocks on a 24-column grid, and invite people; users fill forms. No SQL, formulas or scripts for any role.

Records live in an entity–attribute–value (EAV) catalog while the model changes. **Apply** materializes them into real tables with typed columns, foreign keys and indexes; **Return** brings them back. Both directions are verified and backed up.

## Run

PostgreSQL 16 or newer and libvips (`brew install vips`, `apt install libvips`).

```sh
just setup
just dev              # http://localhost:3000
```

`just demo` creates a company with a coffee roastery in English, `just demo ru` one with a housing company in Russian, and prints the address: a year of records entered by several people, files, dashboards and an activity log. Accounts: `admin@`, `manager@` and `user@metable.local`, password `password`.

## Companies and projects

| Address           | Opens                                                |
| ----------------- | ---------------------------------------------------- |
| `/`               | registration, or the address of a registered company |
| `/acme`           | projects and sign-in of the company                  |
| `/acme-warehouse` | one project                                          |

- One database. Each company and each project has its own schema and its own `NOLOGIN` role; a connection is opened as that role, so PostgreSQL itself refuses to read another schema. The registry of companies is closed to all of them.
- People belong to a company and open only the projects they are invited to; administrators open all of them. Data, pages, files, activity and storage mode belong to a project.
- The application role needs `LOGIN CREATEROLE` and its own database, not superuser rights.
- `METABLE_SIGNUP=closed` leaves registration open for the first company only.
- Up to `METABLE_PROJECT_POOLS` connection pools stay open; the least recently used idle one is closed first.

## Deploy

Everything on one machine with Docker, PostgreSQL included; with a domain it obtains a certificate, without one it serves plain HTTP:

```sh
PGPASSWORD=... METABLE_DOMAIN=metable.example.com docker compose up -d --build
```

To a bare Ubuntu server over SSH with an existing PostgreSQL, without downtime on updates; Docker is installed if missing:

```sh
PGHOST=... PGPASSWORD=... just release 203.0.113.10 metable.example.com
```

Kamal builds the committed tree. Behind a reverse proxy or CDN, list its address ranges in `METABLE_TRUSTED_PROXIES`, separated by spaces, and accept web traffic from it only; otherwise sign-in limits count the proxy instead of the visitor.

Files, backups and the generated secret live in the `storage` volume; back it up together with the database, roles included.

## Stack

Ruby 4.0, Rails 8.1, Hotwire, Slim, Tailwind, Gridstack. Interface languages: English, Russian, Taiwanese Mandarin, German; the company picks a default at setup, every person can switch. Variables: `.env.example`.

## Commands

`just` lists everything. `just check` runs all of the below; any warning fails it.

| Recipe      | Checks                                                                                                                                                                                                                                                 |
| ----------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `just lint` | Ruby (`rubyfmt`, RuboCop, Reek), Slim (`slim-lint`), JavaScript, CSS, HTML, JSON and YAML (Biome, `yamllint`), shell (ShellCheck, `shfmt`), `Dockerfile` (`hadolint`), Compose, spelling (`typos`), Markdown, translations (`i18n-tasks`), autoloading |
| `just sec`  | Brakeman, `bundler-audit`, `importmap audit`, `bun audit`, secrets in history (`gitleaks`)                                                                                                                                                             |
| `just t`    | unit, integration and system tests; an N+1 query fails the test (Prosopite)                                                                                                                                                                            |

`just fmt` fixes what can be fixed. Tools outside the lockfiles: `brew install just rubyfmt bun shfmt shellcheck hadolint yamllint typos-cli gitleaks`, and Chrome for system tests.

## Design

- Keys are per entity and survive Apply and Return; materialized tables use them as primary keys.
- In EAV mode filters, search, ordering, sums, charts and summary tables run in SQL over `meta_values`; numbers and links have an indexed numeric column.
- Apply and Return copy in batches of 500 and verify each table by row count and an order-independent fingerprint: the XOR of 64-bit prefixes of SHA-256 over canonical rows. A JSON backup precedes both. A switch runs in the background in one transaction and shows its progress; one that stops reporting is marked as interrupted. People keep reading, changes are refused until it ends.
- Uncastable values block Apply until cleared. `required` stays an application rule.
- Numbers, charts and summary tables are cached until the project's activity log grows.
- Computed parameters are evaluated on read and have no column.
- A Files detail holds any number of pictures and documents per record; picture blocks take an upload too. Files live on disk under `storage/files`, one directory per project, thumbnails are made on first view, and `just backup` copies every file next to the JSON.
- Dashboards are pages: a period picker drives every number, chart, table and summary table on the page; numbers compare with the previous period; charts split by a second detail; clicking a bar, slice or cell opens the matching records. Latest entries, by-person and per-day blocks read the activity log. **Build an overview** on any thing creates a managers-only page to start from.
- Live blocks read public JSON endpoints only; addresses resolving to loopback, private or link-local ranges are refused, and the connection goes to the address that was checked. Responses are cached in a bounded in-process store.
- People edit and delete only records their block shows, with its filters applied.
- Every write is logged with author and diff; updates can be undone and deleted records restored.
- Materialized tables are mapped to model classes cached per process and invalidated by a schema version stamp, so several Puma workers stay consistent after live DDL.
- Production reads `SECRET_KEY_BASE` or the file generated at `storage/secret_key_base`; `METABLE_HOSTS` restricts accepted hostnames, `METABLE_SSL=false` turns off the HTTPS redirect, `WEB_CONCURRENCY` enables Puma workers. No credentials are stored in the repository.

## License

MIT, see `LICENSE`.
