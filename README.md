<p align="center"><img src="docs/icon.png" width="160" alt="Learn SQL icon"></p>

<h1 align="center">Learn SQL</h1>

<p align="center"><em>from query to disk</em></p>

<p align="center"><strong>English</strong> · <a href="README.pt-BR.md">Português</a></p>

<p align="center">
A SQL course that runs on a real PostgreSQL, in a native macOS app.<br>
Every example in the text runs against the database, every exercise is graded by tests,
and the labs show the planner and transactions from the inside.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-26%2B-black?logo=apple" alt="macOS 26+">
  <img src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white" alt="Swift 6">
  <img src="https://img.shields.io/badge/SwiftUI-Liquid%20Glass-0A84FF" alt="SwiftUI">
  <img src="https://img.shields.io/badge/PostgreSQL-18-4169E1?logo=postgresql&logoColor=white" alt="PostgreSQL 18">
</p>

![Welcome screen](docs/screenshots/welcome.png)

## What's inside

- **A complete guide:** 33 chapters in 8 parts, from the relational model to storage, MVCC and OLAP. 356 sections with runnable examples, exercises inside the text, questions and figures.
- **34 exercises** in 4 modules, graded by automated tests. When a test fails, the app shows the expected and the actual result side by side.
- **Query editor** connected to the `loja` database, with history and the schema always at hand.
- **Execution plan:** `EXPLAIN ANALYZE` drawn as a tree, with indexes and planner settings you can switch on and off.
- **Concurrency lab:** two real sessions fighting over the same rows, with locks detected live.
- **Store schema:** tables, columns, indexes and constraints read from the catalog, plus a diagram.

The app is bilingual: interface and content in English and Brazilian Portuguese (in Portuguese it is called *SQL a fundo*). On first launch it follows the first macOS language (Portuguese in any region gives Portuguese, anything else English). The **Language** menu switches on the spot, without relaunching, and remembers the choice. The example database, `loja` (Portuguese for "store"), keeps its Portuguese table and column names in both languages, because the SQL in the examples and exercises is the same; in English, the schema screen says what each table holds. Progress is shared too.

## Chapters

The text is written to be read, not just looked up. Headings use the system font and the body uses a serif in a narrow reading column. Code blocks, figures and tables take the full width.

![Chapter 1, The relational model](docs/screenshots/chapter.png)

The right-hand panel lists the chapter's sections and the exercises that go with the text. Every example has **Run** and **Explain plan** buttons. By default it runs inside a transaction that is rolled back at the end, so nothing you try can break the database. Chapters that need their own tables run in their own schema, with `loja` right behind it on the `search_path`.

| Part | Chapters |
| --- | --- |
| Fundamentals | The relational model, DDL, DML, the logical order of execution |
| Advanced queries | JOINs, aggregation, subqueries and CTEs, window functions, set operations, JSONB, arrays, full-text search and ranges |
| Modeling | Normalization, modeling patterns, antipatterns |
| Performance | Indexes, the planner and EXPLAIN, practical optimization, partitioning and sharding |
| Concurrency and transactions | ACID and isolation levels, MVCC, locks |
| DBMS internals | The life of a query, storage (pages, heap, TOAST, WAL), B+trees, LSM and columnar, join algorithms, the system catalog |
| Programmability and operations | Functions, procedures and triggers, views, security, zero-downtime migrations, replication and backup, SQL in the application |
| Ecosystem | Dialects (PostgreSQL, MySQL, SQLite, SQL Server), the analytical world (OLAP) |

## Exercises

Each exercise comes with the task, the expected columns, up to three hints and the solution. **⌘↩** runs the tests. Every test starts from a fresh copy of the database, made from a template, and compares the result of your last query with the solution's.

![Exercise with a failing test](docs/screenshots/exercise.png)

When a test fails, the app explains why ("12 rows; 8 expected") and shows both tables side by side. The **Try it** tab runs the code freely and shows the plan.

## Query editor

A SQL editor with syntax highlighting, connected to the `loja` database. You choose between rolling everything back at the end or keeping it with `COMMIT`. The side panel lists the tables with their columns and keys, and keeps a history of what you ran.

![Query editor](docs/screenshots/editor.png)

## Execution plan

`EXPLAIN (ANALYZE, BUFFERS)` becomes a tree you read from the inside out. Each node shows the estimated and actual rows and the cumulative time. In the panel you can turn indexes off one by one and change `work_mem`, `random_page_cost` and the planner's `enable_*` settings, and watch the plan change. Everything runs in a transaction that is rolled back at the end.

![Execution plan](docs/screenshots/plan.png)

## Concurrency lab

Two real connections to Postgres run a script step by step: selling the same product, a lost update, a non-repeatable read, write skew and a deadlock. Each script runs at all three isolation levels. When a session blocks, the app finds out who holds the lock with `pg_blocking_pids` and shows the row versions read with `pageinspect` (`xmin`, `xmax`, `ctid`). In **Free** mode you write both sessions' statements yourself. When you finish, the original values are restored.

![Concurrency lab with session B waiting for a lock](docs/screenshots/concurrency.png)

## Store schema

The 8 tables of the example database, read from the catalog: columns, types, keys, indexes with their DDL, constraints and size on disk. There is also a diagram of the relationships and a ready-to-copy `SELECT`.

![Store schema](docs/screenshots/schema.png)

## How to run

Requirements: macOS 26 or newer, Apple Silicon, Xcode 26 (or the Swift 6 toolchain) and PostgreSQL 18 from Homebrew.

```bash
brew install postgresql@18
```

```bash
git clone https://github.com/spider8/learn-sql.git
```

```bash
cd learn-sql && ./build.sh run
```

`build.sh` builds in release mode and assembles `build/Learn SQL.app` (a Finder in Portuguese shows it as SQL a fundo). With `run`, it also opens the app. `-lang en` or `-lang pt` picks the language for that run only. You can open straight into a screen, for example `./build.sh run -route chapter:c15` or `-route plan`, force the appearance with `-appearance light` and the window size with `-window 1160x680` (the minimum). `-test` opens the screen already in use, with progress in a temporary file: `-route exercise:estoque-baixo -test solution` (or `starter`, or a `.sql` file) runs the tests, `-route editor -test run` runs the query and `-route concurrency -test 4` steps the script forward four times.

On first launch the app creates its own cluster in `~/Library/Application Support/SQLaFundo`. The server listens only on a Unix socket, with no TCP port, and does not interfere with any other Postgres you have installed. It then loads the `loja` database and the extensions, showing the progress in the sidebar. When you quit the app, the server shuts down.

Progress (exercise and example code, answers, chapters read) is kept in `progresso.json` in the same folder, and is the same in both languages. To start over, **Learn SQL › Reset Progress…** erases it after asking; the `loja` database has its own **Database › Reset the loja Database…**.

### Tests

```bash
swift test
```

The tests start a real Postgres. They cover splitting scripts into statements, comparing results, errors and cancellation. They also check, in both languages, that every exercise's solution passes all its tests and that the starter code does not; an answer that does nothing and 86 plausible wrong answers are refused as well. The guide's 1,451 examples run one by one: without an error, or with the error the example announces. Other tests check that the English guide has the same chapters, blocks, ids and SQL as the Portuguese one. They take about five minutes. Don't open the app while they run: both use the same server and the same grading database.

## How it's built

- **SwiftUI** with the macOS 26 visual language: `NavigationSplitView`, a full-height translucent sidebar, glass buttons (`.glass`, `GlassEffectContainer`) and a transparent toolbar.
- **AppKit** where SwiftUI doesn't reach: the code editor (`NSTextView` with a line-number ruler) and the sidebar's translucent material.
- **Icon** in Icon Composer format (`Icon/AppIcon.icon`): three glass slices of a database cylinder, each narrower and deeper, from the query to the disk. `build.sh` compiles it with `actool`.
- **libpq** called directly from Swift (`Sources/CLibPQ`), with no external dependencies.
- **SQLCore** is the testable part: server, connections, exercise grading and content loading.
- The Portuguese content (guide, exercises, labs and database) comes from two HTML artifacts in `tools/sources/`. `tools/extract.mjs` turns them into the JSON files in `Resources/`:

  ```bash
  node tools/extract.mjs
  ```

  The source guide was written for PGlite, a PostgreSQL that runs inside the browser. `tools/native.mjs` replaces the passages that would be false on the app's server (background processes, `fsync`, `lz4`, extensions, timeouts), without touching the HTML.
- **The English** does not come from the HTML. Each translated passage lives in `tools/translations/en/`, keyed by its place in the Portuguese structure and stamped with a fingerprint of the text it came from. `tools/i18n.mjs` builds `Resources/en/` by copying the structure, ids and SQL from the Portuguese and swapping only the text. If a Portuguese passage changes (a new correction, a new extraction), its translation goes stale and the English build stops and lists what changed, instead of wiping or misaligning the English. The same tool checks that translated SQL changed only in comments, that tags and inline code are unchanged, and that no Portuguese is left in the English (nor English in the Portuguese interface strings):

  ```bash
  node tools/i18n.mjs check
  ```

```
Sources/
  CLibPQ/        libpq system module
  SQLCore/       Postgres, connections, grading, content models
  LearnSQL/      the app: chapters, exercises and labs
Resources/       database.json, and the content in pt/ and en/ (guide, exercises, labs)
Tests/           SQLCore tests against a real Postgres
tools/           content extractor, the source HTML and the English translations
Icon/            the icon (.icon with SVG layers) and the script that compiles it
```

`gotchas.md` records the pitfalls found along the way, from SwiftUI to Postgres.
