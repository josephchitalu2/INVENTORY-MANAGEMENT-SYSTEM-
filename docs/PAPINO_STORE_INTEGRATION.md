# Papino Store Edition Integration Plan

## Status

Preparatory integration work only. The Papino store application has **not** yet been copied into this repository. This document records the verified source layout, preservation requirements, and acceptance checks so the two versions can be combined without losing store behaviour or touching live shop data.

## Canonical source strategy

Use the current repository core as the base. Do not replace the newer `ims.py` with the older Desktop copy.

Preserve the current core improvements, including finite-value validation, inactive-account checks, collision-resistant CSV report creation, and the rule that unit changes require an explicit stock-conversion workflow. The integration branch adds regression coverage for both kilogram-to-piece and piece-to-kilogram changes when the quantity is a whole number.

The older Papino core prohibited unit changes because changing a unit can reinterpret existing stock and history. The canonical core should continue to reject such changes until a separately designed, audited conversion workflow exists.

## Papino source files to bring in

From the verified Desktop source directory, review and integrate these store-specific files:

- `papino.py`
- `store_app.py`
- `store_setup.py`
- `store_restore.py`
- `start-store.sh`
- `requirements-store.txt`
- `templates/papino.html`
- `templates/papino_receipt.html`
- `templates/store_account.html`
- `templates/store_index.html`
- `templates/store_login.html`
- `tests/test_pos.py`
- `tests/test_store.py`
- `docs/PAPINO_V1.md`
- `docs/STORE_SETUP.md`

The Desktop `tests/test_web.py` was observed to be identical to the repository's current `tests/test_web.py`; do not copy it over the canonical version.

Review and reconcile the Desktop `README.md`, `docs/ROADMAP.md`, and `docs/TECHNICAL.md` manually. Do not overwrite the newer repository documentation wholesale.

## Dependency strategy

Keep the repository's root `requirements.txt` as the shared Flask dependency source (currently Flask 3.1.3).

Keep the store runtime dependencies separate in `requirements-store.txt`, including:

- `-r requirements.txt`
- `waitress==3.0.2`
- `tzdata==2025.2`

Review the timezone dependency against the application's actual timezone usage before updating its pin.

## Database safety requirements

The store app's `create_app(data_dir=None)` defaults to `~/.local/share/chitalu-ims` unless an explicit `data_dir` or `IMS_DATA_DIR` is supplied. Starting the app with no override can therefore access the live Papino database.

Every automated store/POS test and integration smoke test must pass a unique temporary data directory. Never run the store app with its default data directory during integration testing.

Do not copy, replace, reset, migrate, or delete the live `inventory.db`, `inventory.db-wal`, or `inventory.db-shm` files as part of this source integration. Database migrations, if later needed, must be a separate versioned, backed-up, reviewed operation.

## SQLite connection lifecycle

The Desktop store backup helper uses SQLite connection context managers as if they close connections. They manage transaction boundaries but do not themselves guarantee connection closure.

Before integrating `store_app.py`, change the backup helper to close both connections explicitly (for example, with `contextlib.closing`) and add a focused regression check that the backup path completes without leaking handles. Review all other raw SQLite connection creation sites as well.

## Latest combined local verification (2026-12-15)

After importing the 15 Papino-specific source, template, dependency, test, and documentation files into the local integration checkout, the maintainer ran:

- Python compilation: passed (`compileall -q .`).
- Combined unittest discovery: **38 tests passed in 5.644 seconds** on Python 3.14.10.
- Breakdown: 9 inventory guard tests, 17 POS tests, 4 store tests, 2 report-export tests, and 6 browser/web tests.
- Test environment: a temporary `IMS_DATA_DIR` was exported; POS/store tests also create their own temporary directories; browser workspace uses in-memory SQLite.
- The test run still emitted `ResourceWarning` messages for unclosed SQLite connections. Treat the suite as functionally passing but not warning-clean; investigate and fix connection ownership/closure before merge.

This result is from the maintainer's local working tree. The imported POS/store files are not yet committed to the integration branch, so the current GitHub Actions run still covers only the canonical core tests and must not be described as a 38-test CI run.

## Verified test baseline

- Canonical GitHub core: **17 tests passed** on the integration branch in GitHub Actions (Python 3.12), including the added whole-stock unit-conversion regression.
- Desktop Papino source: **27 tests passed** locally with Python 3.14. The run emitted repeated `ResourceWarning` messages about unclosed SQLite connections; resolve these before treating the POS suite as warning-clean.
- The two observed suites are not yet a combined suite. Run both after integration, with POS/store tests isolated to temporary directories.

## Integration acceptance checklist

- [ ] Add the Papino store modules, templates, scripts, dependency file, and store-specific documentation.
- [ ] Retain the current canonical `ims.py`, `app.py`, CI workflow, security files, and newer docs.
- [ ] Retain the explicit unit-conversion restriction and its regression tests.
- [ ] Fix SQLite backup connection closure and review all connection ownership/teardown paths.
- [ ] Verify all POS/store tests use temporary data directories.
- [ ] Verify the browser demo continues to use its in-memory database.
- [ ] Run Python compilation, smoke checks, the full canonical core tests, and all Papino POS/store tests.
- [ ] Review the final diff for secrets, local paths, database files, backups, and generated reports.
- [ ] Confirm no live database file is staged.
- [ ] Open and review a complete integration PR; do not merge until checks and diff review are clean.

## Local source paths observed during discovery

The source copy used for the local 27-test run was:

`~/Desktop/PAPINO_POS_IMS_v1`

The canonical repository clone is:

`~/projects/INVENTORY-MANAGEMENT-SYSTEM-`

These paths are local-machine references for the maintainer and should not be treated as runtime paths by the application.
