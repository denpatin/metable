# Metable

No-code builder for relational data on Rails. Managers describe things and their details in plain words, compose pages from blocks on a 24-column grid, and invite people; users fill forms. No SQL, formulas or scripts for any role.

Records live in an entity–attribute–value (EAV) catalog while the model changes. **Apply** materializes them into real tables with typed columns, foreign keys and indexes; **Return** brings them back. Both directions are verified and backed up.

## Run

```sh
just setup            # SQLite
DB=postgres just setup
just dev              # http://localhost:3000
```

Thumbnails need libvips: `brew install vips` or `apt install libvips`.

The first request creates the workspace and its administrator. `just demo` fills an empty workspace with a coffee roastery in English, `just demo ru` with a housing company in Russian: a year of records entered by several people, files, dashboards and an activity log. Accounts: `admin@`, `manager@` and `user@metable.local`, password `password`.

Ruby 4.0, Rails 8.1, Hotwire, Slim, Tailwind, Gridstack. Interface languages: English, Russian, Taiwanese Mandarin, German; the company picks a default at setup, every person can switch. Tools: `just`, `rubyfmt`, `npx`, Chrome for system tests. Variables: `.env.example`.

## Commands

`just` lists everything. `just t` tests, `just tt` on both databases, `just fmt`, `just lint`, `just sec`, `just bench 50000`, `just backup`, `just demo`, `just demo ru`.

## Design

- Keys are per entity and survive Apply and Return; materialized tables use them as primary keys.
- In EAV mode equality, emptiness, substring and period filters, search, ownership and text ordering run in SQL as correlated `EXISTS` and `IN` subqueries over `meta_values` and `activities`; rows are read with `pluck`, pages load only their rows, and reference labels are fetched in bulk per target. Numeric comparisons and numeric ordering are evaluated in memory over the SQL-filtered set. Values of a new record are written in one `INSERT`.
- Apply and Return copy in batches of 500 and verify each table by row count and an order-independent fingerprint: the XOR of 64-bit prefixes of SHA-256 over canonical rows. A JSON backup precedes both. Each switch runs in one transaction; DDL is transactional on PostgreSQL and SQLite only.
- Uncastable values block Apply until cleared. `required` stays an application rule.
- Computed parameters are evaluated on read and have no column.
- A Files detail holds any number of pictures and documents per record; picture blocks take an upload too. Files live on disk under `storage/files`, thumbnails are made on first view, and `just backup` copies every file next to the JSON.
- Dashboards are pages: a period picker drives every number, chart, table and summary table on the page; numbers compare with the previous period; charts split by a second detail; clicking a bar, slice or cell opens the matching records. Latest entries, by-person and per-day blocks read the activity log. **Build an overview** on any thing creates a managers-only page to start from.
- Live blocks read public JSON endpoints only; addresses resolving to loopback, private or link-local ranges are refused. Responses are cached in a bounded in-process store.
- Every write is logged with author and diff; updates can be undone and deleted records restored.
- Materialized tables are mapped to model classes cached per process and invalidated by a schema version stamp, so several Puma workers stay consistent after live DDL.
- Production needs `SECRET_KEY_BASE`; `METABLE_HOSTS` restricts accepted hostnames, `WEB_CONCURRENCY` enables Puma workers. No credentials are stored in the repository.

## License

MIT, see `LICENSE`.
