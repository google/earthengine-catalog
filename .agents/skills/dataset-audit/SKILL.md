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
   and readable in Earth Engine, and visually verify any `.js` and
   `*_preview.js` scripts in the Earth Engine Code Editor.

## Additional Audit Checks

Focus on defects that automated checkers under `checker/` do not catch:

*   **Live assets and scripts:**
    *   **Assets:** Confirm collections are non-empty, no band is entirely
        masked, asset IDs match across `.jsonnet`, `.js`, and `*_preview.js`,
        non-target classes are properly masked, and valid zero values are not
        masked out as nodata.
    *   **Example scripts (`.js`):** Confirm `.filterDate(...)` hits real
        unmasked data and `min`/`max` plus layer labels match any unit scaling.
    *   **Preview scripts (`*_preview.js`):** Confirm visualization runs before
        `ui.Thumbnail` (via `.visualize(...)` for raw rasters or `.style(...)`
        for tables, since thumbnail generation ignores `min`/`max`/`palette` in
        `ui.Thumbnail` `params`), the blended image is passed rather than the
        unblended layer when a background layer is built, and the thumbnail is
        not ~99% one class.
*   **Paper alignment and upstream licensing:** Cross-check `description`
    (including usage claims and limitations) against the linked paper or
    preprint for contradictions, missing accuracy or pixel-count area caveats,
    version mismatches, or shared suite citations omitting a dataset. Identify
    third-party inputs from both the paper and live asset properties
    (distinguishing copied or adapted inputs from ML training labels or cloud
    masks), flag upstream sources without a stated license, and check required
    upstream notices (see
    [`docs/data_and_licensing.md`](../../../docs/data_and_licensing.md#terms-of-use-and-license-links)).
*   **Siblings and scope:** Watch for placeholder dates, copy-pasted sibling
    dates or versions, and swapped class codes or palettes across siblings.
    Exclude unrelated files (such as `.gitignore`).
