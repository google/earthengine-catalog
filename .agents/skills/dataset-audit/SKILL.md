---
name: dataset-audit
description: >-
  Audits Google Earth Engine Public Data Catalog dataset entries and diffs
  (STAC Jsonnet metadata, example and preview scripts, live assets, and dataset
  registries). Use when authoring or auditing catalog dataset entries in this
  repository.
---

# Earth Engine Dataset Audit

Audit catalog dataset entries and diffs against the automated checkers and the
modular documentation in `docs/`.

## Workflow

1. **Inspect the target entry or diff:** Identify every relevant or modified
   `.jsonnet`, `.libsonnet`, `.md`, `.js`, and registry file
   (`non_commercial_datasets.jsonnet`, `share_alike_datasets.jsonnet`,
   `catalog/catalog.jsonnet`).
2. **Run automated checks:** Build the Jsonnet catalog and run the Python
   checkers under [`checker/`](../../../checker/) following
   [`docs/install.md`](../../../docs/install.md). Fix checker errors before
   manual audit.
3. **Verify against the relevant topic guides:** Read
   [`AGENTS.md`](../../../AGENTS.md) and load only the guides in `docs/`
   matching the files in scope (plus
   [`catalog/TEMPLATE/`](../../../catalog/TEMPLATE/) for new datasets).
4. **Verify live assets and scripts:** Confirm referenced assets are uploaded
   and readable in Earth Engine, and remind the author to visually verify any
   `.js` and `*_preview.js` scripts in the Earth Engine Code Editor.
