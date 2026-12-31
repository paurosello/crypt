# Crypt mail store with BloodQLC

This branch moves 12 fixed statements in `libs/post/core.blood` and `labels.blood` to [named SQL](queries.sql). The [generated functions](../libs/post/mail/queries.blood) borrow Crypt's open `sqlite.Db`, use its cache and preserve the caller's transactions and SQLite errors. They are included in this branch. **You don't need BloodQLC to run the benchmark.**

## Run with synthetic mail

From the repository root on Linux, use Blood 0.0.28 on PATH, Clang 19, SQLite development headers and library, GNU sed and Python 3.9+. The study builds only `post`, `letter` and `sqlite` in `.build/`, independently of the desktop app's 0.0.27 toolchain. Use a full checkout with the [baseline commit](https://github.com/anomalyco/crypt/commit/1170e67be7b5f88ca4e2fbfdf47d375fe5a90025) available.

```sh
sh study/build.sh migrated
.build/migrated/run :memory:
```

The output columns are workload, round, iterations, total nanoseconds and checksum. To compare all three builds and replace `study/results.csv` with your samples:

```sh
sh study/build.sh original
sh study/build.sh cache
python3 study/measure.py
```

The [fixture](fixture.blood) adapts the [BloodQLC study](https://github.com/paurosello/bloodqlc/tree/main/benchmarks/anomalyco) to call Crypt's own helpers. It creates 1,024 messages, 128 mailboxes and eight accounts. Each process checks duplicate rejection, reuse after failure, rollback and missing data. The driver compares round checksums and final file dumps across all three builds. Run Python with assertions enabled.

## Reading the results

The original and cache-only builds come from the same pinned commit. Cache-only changes four label statements to use Crypt's existing cache. Migrated uses this checkout. The driver runs all six orders on fresh databases, in memory and on disk (WAL, FULL). Each workload gets one warmup and six measured rounds. The first three numbers are medians of process medians in µs per operation, then the median, minimum and maximum paired original/migrated speedups. Batch creation reports time per label in a 32-label transaction.

The included [samples](results.csv) used `taskset -c 4 python3 study/measure.py` on a Ryzen 5 PRO 8500GE, ext4 and system SQLite 3.46.1. On disk, custom-label lookup was 2.11× faster and ordered mailbox listing 1.45× faster. Caching alone came within 1% of both generated median times. Four-query reads varied from 0.68× to 1.04×. This measures store operations, not desktop or sync performance.

## Regenerate only with the borrowed-connection generator

The required BloodQLC build is local to Hermes and has not been published. It supports `crypt_sqlite: true` plus `borrow_connection: true` in [sqlc.yaml](sqlc.yaml). Older generators may produce an owning session instead. With the matching binary in the sibling checkout:

```sh
../bloodqlc/bloodqlc generate -f study/sqlc.yaml
../bloodqlc/bloodqlc diff -f study/sqlc.yaml
```
