#!/usr/bin/env bash
set -e
cd -- "$(dirname -- "$0")"
if [ ! -x .venv/bin/python ]; then
  echo 'Install the store edition using the steps in docs/STORE_SETUP.md first.'
  exit 1
fi
exec .venv/bin/python store_app.py
