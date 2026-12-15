# Papino Store Edition Integration

## Status

The Papino offline, single-PC store edition is integrated on branch
`integration/papino-pos-v1` and proposed for review in
[PR #11](https://github.com/josephchitalu2/INVENTORY-MANAGEMENT-SYSTEM-/pull/11).
The branch is based on the current `main` commit and has not been merged.

The integration preserves the repository's canonical `ims.py`, `app.py`,
browser demo, security controls and documentation. It adds the Papino POS modules,
templates, setup/recovery tools, store dependencies, tests and operational guides.
The explicit stock-unit conversion restriction remains in place: unit changes are
rejected until an audited stock-conversion workflow exists.

## Integrated files

The store-specific additions are:

- `papino.py`, `store_app.py`, `store_setup.py`, `store_restore.py`
- `start-store.sh` and `requirements-store.txt`
- `templates/papino.html`, `templates/papino_receipt.html`,
  `templates/store_account.html`, `templates/store_index.html`,
  `templates/store_login.html`
- `tests/test_pos.py` and `tests/test_store.py`
- `docs/PAPINO_V1.md` and `docs/STORE_SETUP.md`

The canonical browser test file was retained rather than replaced with the
identical file from the older Desktop source. The root `README.md` and CI
workflow were updated in place instead of being replaced wholesale.

## Dependency strategy

The root `requirements.txt` remains the shared Flask dependency source.
`requirements-store.txt` includes that file plus the pinned store runtime
dependencies `waitress==3.0.2` and `tzdata==2025.2`. CI installs the store
requirements so the integrated server modules are validated in the workflow.

On EndeavourOS/Arch, use the project's virtual environment for pip operations;
do not install project dependencies into the externally managed system Python.

## Database safety requirements

The store app defaults to `~/.local/share/chitalu-ims` unless an explicit
`data_dir` or `IMS_DATA_DIR` is supplied. Starting the app without an override
can therefore access the live Papino database.

Automated POS/store tests use temporary data directories. The browser demo
continues to use its isolated in-memory workspace. Do not copy, replace, reset,
migrate or delete the live `inventory.db`, `inventory.db-wal` or
`inventory.db-shm` files during source integration. Any future database
migration must be a separate, versioned, backed-up and reviewed operation.

## SQLite connection lifecycle

The backup helper now closes both SQLite connections explicitly with
`contextlib.closing`; the restore path and test-owned SQLite connections were
also reviewed and updated to close handles. The restore flow commits its session
revocation changes. The local full suite was run with ResourceWarning monitoring
and completed without unclosed-connection warnings.

## Verification completed (2026-12-15)

Local verification on Python 3.14.10:

- Python compilation passed.
- Full unittest discovery: **38 tests passed**.
- ResourceWarning/tracemalloc monitoring completed without unclosed SQLite
  connection warnings.
- Dependency consistency check passed in `~/.venvs/ims-integration`.

GitHub Actions verification:

- Pull-request workflow run **#23** (run ID `49551944082`) completed successfully
  on the integrated branch.
- The workflow passed dependency installation, core compilation, smoke check
  and full unittest discovery.
- The CI log reported **38 tests passed** on Python 3.12 with no traceback or
  unclosed-database warning.

The integrated branch head at the time of the first full CI verification was
`7c71cbdd1651615486a8f94cea68dbf0c7df9c9b`. Follow-up documentation, catalog
and CI refinements are tracked in the same draft PR and must pass their own
latest workflow run before review/merge.

## Acceptance status

Completed in the repository:

- [x] Integrate the Papino modules, templates, scripts, dependency file, tests and guides.
- [x] Retain the canonical inventory core, browser demo and existing web tests.
- [x] Retain the stock-unit conversion restriction and regression coverage.
- [x] Close SQLite connections in backup/restore and affected tests.
- [x] Keep POS/store automated data isolated from the live store directory.
- [x] Keep the browser demo on its in-memory workspace.
- [x] Run compilation, smoke checks and the combined 38-test suite locally and in CI.

Still required before live trading:

- [ ] Review the final PR diff for secrets, local paths, database files, backups
  and generated reports.
- [ ] Perform full graphical-browser visual acceptance on the actual store PC.
- [ ] Test the receipt printer and any intended peripherals; no direct scale,
  register, drawer, camera, Zanaco or Airtel integration is claimed.
- [ ] Run a full practice shift and verify its totals against manual records.
- [ ] Test backup and restore in a separate training data directory.
- [ ] Complete owner approval and operational sign-off.

This is a one-PC, loopback-only application. It is not a LAN or internet
deployment, and it makes no fiscal-device or tax-compliance claim.

## Maintainer working-copy paths

The source copy used during integration was `~/Desktop/PAPINO_POS_IMS_v1`.
The canonical clone is `~/projects/INVENTORY-MANAGEMENT-SYSTEM-`. These are
maintainer machine paths, not application runtime dependencies.
