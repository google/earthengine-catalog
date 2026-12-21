# Earth Engine Catalog Data Quality and Licensing

## Validating Live Earth Engine Assets

Referenced Earth Engine assets (both external publisher projects such as
`projects/<PUBLISHER>/assets/...` and assets added to the catalog) should
already be uploaded before writing or reviewing a dataset description. Inspect
the live assets with `earthengine` to check both
the data and the STAC metadata:

```shell
earthengine asset info <ASSET_ID>
```

This works with normal read access on any readable asset, so it confirms the
asset exists and is readable. For a single image, `asset info` returns the asset
type, bands (names, data types, CRS/scale, and pyramiding policy), properties,
timestamps, and geometry. For a table (`FeatureCollection`), it returns asset
type, feature count, properties, timestamps, and geometry—use the Code Editor
check below to inspect table column names and types.

*   To make an owned asset publicly readable without overwriting existing
    readers or writers, run `earthengine acl ch -u AllUsers:R <ASSET_ID>` (do
    not use `earthengine acl set public`, which replaces existing ACL entries).
*   If a dataset is intentionally restricted to an allowlist, document how users
    request access in `description` and grant read access to
    `earthengine-data@google.com` and `gestalt-ingest-plus-robots@google.com`.

If `earthengine` is not yet authenticated, run `earthengine authenticate`. In
unconfigured environments where `ee.Initialize` fails with `no project found`,
set a default Cloud project or pass `--project` before the subcommand:

```shell
earthengine set_project <YOUR_CLOUD_PROJECT>
earthengine \
  --project=<YOUR_CLOUD_PROJECT> \
  asset info <ASSET_ID>
```

For an `ImageCollection` or a `folder` dataset, `earthengine asset info` only
returns collection-level metadata and omits bands, CRS/scale, pyramiding policy,
timestamps, and geometry, while `earthengine ls` only prints child asset IDs.
List child assets and run `earthengine asset info` on sampled child IDs to check
item-level metadata:

```shell
earthengine ls --max_items=10 <COLLECTION_ID>
earthengine ls --filter='start_time>"2024-01-01T00:00:00+00:00"' <COLLECTION_ID>
earthengine asset info <CHILD_ASSET_ID>
```

Note: `--filter` applies to `ImageCollection` assets only and is ignored on
`folder` assets.

### Code Editor and API Quality Checks

Run read-only checks in the
[Earth Engine Code Editor](https://code.earthengine.google.com/) (or Python API)
to inspect table schemas and catch collection-wide gaps or pixel anomalies:

```js
// Inspect table column names and types:
print(ee.FeatureCollection('<TABLE_ID>').limit(0));
print(ee.FeatureCollection('<TABLE_ID>').first());

// Check timestamps across the entire ImageCollection (not only .first()):
var col = ee.ImageCollection('<COLLECTION_ID>');
print('Total images:', col.size());
print('Missing time_start:',
      col.filter(ee.Filter.eq('system:time_start', null)).size());
print('Min/max time_start:',
      ee.Date(col.aggregate_min('system:time_start')),
      ee.Date(col.aggregate_max('system:time_start')));

// Sample pixel min/max and nominal scale (select each band if scales differ):
var img = col.first();
var world = ee.Geometry.Polygon(
    [-180, 90, -180, -90, 180, -90, 180, 90], null, false);
print('Nominal scale (m):', img.select(0).projection().nominalScale());
print('Sampled min/max:',
      img.reduceRegion({
        reducer: ee.Reducer.minMax(),
        geometry: world,  // Or use a smaller sample ROI.
        bestEffort: true,
        maxPixels: 1e7,
      }));
```

## Data Normalization

One of the benefits of Earth Engine for end users is uniform presentation of
data with few surprises. This is achieved by making sure the datasets are
normalized to a common form as much as possible during the
ingestion/preparation phase, which means a little bit more work up front for
data producers.

Here is some advice for data normalization.

1. For global datasets, prefer single assets over tiled mosaics.

1. Images with the same band signatures should be in the same image collection.
However, collections should be homogeneous - if not all assets in a collection
have the same band names and pixel data types (mixed types such as `int8` and
`uint8` cause `.mosaic()` to fail), either reingest the assets to make the bands
the same or use multiple collections. If one collection intentionally contains
multiple releases (for example, via a `version` or `collection_id` property),
document the required filter in `description`.

1. Place primary data bands before QA or quality bands, and use human-readable
band names rather than generic placeholders such as `'b1'` or `'B01'` for named
physical or thematic products (standard multispectral sensor channel identifiers
such as `B1`/`B01` on Landsat, Sentinel, HLS, or ASTER are acceptable).

1. Set UTC `system:time_start` and `system:time_end` (epoch milliseconds) on
every child image in an `ImageCollection`, and `system:time_start` (plus
`system:time_end` when applicable) on individual features in time-indexed
`FeatureCollection` tables, so `.filterDate()` works reliably (equal
`system:time_start` and `system:time_end` values are valid for instantaneous
snapshots). Check the entire collection (not only `.first()`) for null
timestamps, unexpected cadence gaps, stalled updates, or empty placeholder
tiles.

1. Make sure bands with non-continuous values (e.g., classification or bitmask
bands) are ingested with the pyramiding policy MODE, not the default policy
MEAN. Use MEAN for continuous values and quantitative observation-count bands.

1. Don't mix continuous and classification values in the same band - create two
separate bands in such cases.

1. To allow for default visualization of classification bands with predefined
colors, use properties with comma-separated strings. See the [documentation for
the `asset set`
commands](https://developers.google.com/earth-engine/guides/command_line#asset)
for details.

1. Sample pixel values and nodata masks across multiple regions to verify there
is no unsigned integer underflow (for example, `uint16` values near 65,535
corrupting MEAN pyramids) or other anomalies, no undocumented class codes
outside `gee:classes`, and that nodata masking matches `description`.

1. Verify metadata parity with live assets: `gsd` matches
`projection().nominalScale()`, spatial and temporal `extent` match the live
assets without clipping border pixels, and `gee:schema` column types match live
table columns.

1. For linked or related collections, verify that child asset counts, dates, and
coverage are consistent across datasets to catch silent export drops.

## Licensing and Terms of Use

Datasets must contain information about the license, and ideally the license
must be non-restrictive, that is, allow:

1.  Unrestricted redistribution
1.  Commercial use
1.  No special requirements other than attribution (in particular, try to avoid
    share-alike licenses).

If there is no license and the dataset owner asks for a recommendation, suggest
[CC-BY-4.0](https://spdx.org/licenses/CC-BY-4.0.html).

Exception: data produced by NOAA and NASA effectively have the public domain
license, but don't always state that directly. Instead, they list institutional
policies that all their data are free to use.

### Choosing `license` (`spdx.libsonnet`)

Import [`catalog/spdx.libsonnet`](../catalog/spdx.libsonnet) at the top of the
Jsonnet file, pick a license, and use it to set the license fields:

*   **Standard SPDX licenses:** set
    `'gee:terms_of_use': ee.gee_terms_of_use(license)` and
    `ee.link.license(license.reference)` in `links`. Adding a missing standard
    [SPDX license](https://spdx.org/licenses/) requires updating both
    `catalog/spdx.libsonnet` and
    [`checker/node/license_field.py`](../checker/node/license_field.py) (plus
    `MUST_BE_UNUSUAL` in
    [`gee_unusual_terms_of_use.py`](../checker/node/gee_unusual_terms_of_use.py)
    and [`checker/node/non_commercial.py`](../checker/node/non_commercial.py)
    or [`checker/node/share_alike.py`](../checker/node/share_alike.py) if
    restricted).
*   **`spdx.proprietary`:** use for any non-standard license, open or closed.
*   **`spdx.proprietary_non_commercial`:** use (rather than `spdx.proprietary`)
    for non-standard licenses that prohibit commercial use.
*   **`spdx.various`:** use when multiple licenses apply simultaneously to one
    dataset (if the provider offers a choice, pick the most permissive one).

### Terms of Use and License Links

*   links license

    URL for the provider's license (`ee.link.license(url)`).

*   `gee:unusual_terms_of_use`

    True if the terms of use need to be highlighted in the catalog due to having
    more stringent requirements than just attribution (omit when false).

*   `gee:terms_of_use`

    If the data license is not one of the standard SPDX entries, the
    `gee:terms_of_use` field should contain the most important points in the
    provider's terms of use (attribution format, restrictions, etc.) and link to
    the full terms of use document (for `various`, explain each applicable
    license and add an `ee.link.license(url)` link for each).

    Keep `gee:terms_of_use` scoped to this dataset's own license—put required
    attributions for upstream third-party inputs (such as Copernicus Sentinel,
    WorldDEM-30, AlphaEarth Foundations, OpenStreetMap, or JAXA products) in
    `description`, and verify upstream license compatibility (for example,
    `CC-BY-NC-SA-4.0` or `ODbL-1.0` upstream data conflicts with publishing a
    derived dataset under `CC-BY-4.0`).

### Restricted Licenses and Dataset Registries

Add each restricted dataset's ID (or a shared ID prefix without a trailing `/`,
provided it only matches restricted datasets) to the registry file(s) below:
[`non_commercial_datasets.jsonnet`](../non_commercial_datasets.jsonnet) and/or
[`share_alike_datasets.jsonnet`](../share_alike_datasets.jsonnet).

| `license` value | `'gee:unusual_terms_of_use': true` | `non_commercial_datasets.jsonnet` | `share_alike_datasets.jsonnet` |
| :--- | :--- | :--- | :--- |
| `CC-BY-NC-4.0` | Required | Required | Omit |
| `proprietary_non_commercial` | Required | Required | Omit |
| `CC-BY-SA-4.0` | Required | Omit | Required |
| `ODbL-1.0` | Required | Omit | Required |
| `CC-BY-NC-SA-4.0` | Required | Required | Required |

