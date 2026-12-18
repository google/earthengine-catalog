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
asset exists and is readable. For a single image or table, `asset info` returns
the asset type, bands (names, data types, CRS/scale, and pyramiding policy),
properties, timestamps, and geometry. Do not use `earthengine acl get`, as
reading an asset's IAM policy requires owner permissions and fails on non-owned
assets even when they are public.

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
earthengine asset info <CHILD_ASSET_ID>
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
have the same band names and types, either reingest the assets to make the
bands the same or use multiple collections.

1. Use human-readable band names, not the default 'b1', 'b2', etc.

1. Set UTC start and end times on all assets.

1. Make sure bands with non-continuous values (e.g., classification or bitmask
bands) are ingested with the pyramiding policy MODE, not the default policy
MEAN.

1. Don't mix continuous and classification values in the same band - create two
separate bands in such cases.

1. To allow for default visualization of classification bands with predefined
colors, use properties with comma-separated strings. See the [documentation for
the `asset set`
commands](https://developers.google.com/earth-engine/guides/command_line#asset)
for details.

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

*   links license

    URL for the provider's license.

*   `gee:unusual_terms_of_use`

    True if the terms of use need to be highlighted in the catalog due to having
    more stringent requirements than just attribution.

*   `gee:terms_of_use`

    If the data license is not one of the standard SPDX entries, the
    `gee:terms_of_use` field should contain the most important points in the
    provider's terms of use (attribution format, restrictions, etc.) and link to
    the full terms of use document.

