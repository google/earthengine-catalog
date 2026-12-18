# Earth Engine Catalog STAC Fields and Layout

## Overview

### Directory structure

Dataset descriptions are JSON templates in [jsonnet](https://jsonnet.org/)
format that are transformed into [STAC](https://stacspec.org/) JSON files. Each
description is stored in a separate file in a subdirectory of the
catalog/ directory. The subdirectory
name is the first folder of the dataset_id. The jsonnet file names are EE asset
ids, with / changed to underscores. For example, `CGIAR/SRTM90_V4` data are in
[CGIAR/CGIAR_SRTM90_V4.jsonnet](../catalog/CGIAR/CGIAR_SRTM90_V4.jsonnet)

For each dataset, the main file is a
[STAC Collection](https://github.com/radiantearth/stac-spec/blob/master/collection-spec/collection-spec.md).
The tree is connected by
[STAC Catalog](https://github.com/radiantearth/stac-spec/blob/master/catalog-spec/catalog-spec.md).
All datasets are represented as STAC Collections. (The catalog does not
currently use
[STAC Items](https://github.com/radiantearth/stac-spec/blob/master/item-spec/item-spec.md).)

The top level `catalog/catalog.jsonnet` points to all of the `catalog.jsonnet`
files for each subdirectory in sorted order. Each subdirectory's
`catalog.jsonnet` file has child links to each of the STAC Collection jsonnet
files in that subdirectory. Dataset `.jsonnet` files live in a flat, one-level
subdirectory under `catalog/<subdir>/<id_with_underscores>.jsonnet`:

- For publisher assets under `projects/<project>/assets/...`, drop the leading
  `projects/` segment from `<subdir>` while keeping `projects_` in the filename:
  `catalog/<project>/projects_<project>_assets_<name>.jsonnet`.
- Nested subdirectories (such as `templates/` or `includes/`) are used only for
  shared `.libsonnet` and `.md` files, never for dataset `.jsonnet` files.

### Support files

#### libsonnet - support libraries

There are several `libsonnet` support files at the top level that capture common
information and practices across the catalog.

- [earthengine_const.libsonnet](../catalog/earthengine_const.libsonnet):
  Static constants that can be included in jsonnet data or functions.
- [earthengine.libsonnet](../catalog/earthengine.libsonnet):
  Functions that are used across many jsonnet files.
- [spdx.libsonnet](../catalog/spdx.libsonnet):
  A table of license id codes, names, and urls.
- [units.libsonnet](../catalog/units.libsonnet):
  Standardized physical unit strings for bands and schema properties.
- [versions.libsonnet](../catalog/versions.libsonnet):
  Helper for resolving multi-version links (`latest-version`,
  `predecessor-version`, `successor-version`).

Additionally, subdirectories can have their own libsonnet files for constants
and/or functions that are meant only for that specific subdirectory. Example:
catalog/LANDSAT/landsat.libsonnet

The jsonnet function `importstr` will bring in the contents of a file so it can
be assigned to a variable. This is particularly useful for separating out large
blocks of markdown. A markdown editor can then work directly on the text.
Example:
catalog/LANDSAT/terms_of_use.md.

Additional Jsonnet authoring conventions:

- `catalog/<subdir>/description.md` is used by the provider `catalog.jsonnet`
  and is not rendered on individual dataset pages.
- When concatenating `||| ... |||` blocks with `importstr` or string variables,
  keep blank lines between paragraphs so Markdown renders cleanly.
- Keep `local id = '...'` as a literal string rather than constructing it
  dynamically so contributors and search tools can locate dataset files by
  asset ID.
- When a child `.jsonnet` overrides fields inherited from a parent `.libsonnet`,
  update any inherited `description` text as well so counts, units, or field
  summaries stay accurate.

### Character encoding

Use plain UTF-8 characters (for example, `é`, `°`, `µ`, `²`) directly in catalog
`.jsonnet`, `.libsonnet`, and `.md` files—including `title`, `providers`,
`description`, `sci:citation`, `gee:terms_of_use`, and unit strings—instead of
HTML character entities such as `&eacute;` or `&deg;`.

Keep `&lt;` / `&gt;` escaping only around literal placeholder text inside angle
brackets (such as `&lt;date of access&gt;` in citations) so Markdown and HTML
renderers do not strip or parse it as an HTML tag.

Keep ASCII exponents (`^3`, `^-1`) in unit strings. Note that display-field
checkers ([`title.py`](../checker/node/title.py),
[`providers.py`](../checker/node/providers.py),
[`visualizations.py`](../checker/node/visualizations.py)) accept UTF-8 text but
restrict punctuation to their allowlists (for example, `°` is allowed in
`title` and `display_name`, not in `providers.py`).

## STAC fields

*   `id`

    Dataset `id` is the id of the `image`, `image_collection`, `table`,
    `bigquery_table`, or `folder`. Generally, it must be of the form
    `organization/subdivision/dataset/subdataset/version`. Example:
    `NASA/FLDAS/NOAH01/C/GL/M/001`.

    Subdivision can be omitted if it's not present. When the version is at the
    end, it is easier to add data descriptions for new versions. Even if the
    version is not present, there is often an implicit version. Try to locate it
    or ask provider to assign a version. (Note that the version number in older
    datasets is not always placed according to this guideline.)

    Sometimes, there are multiple but related families of datasets that differ
    in their permutations of parameters due to different simulation algorithms,
    different geographical coverage, or different input variables. The decision
    of whether to use multiple levels of folders (e.g.,
    `FOO/A/B/C/D/V001/20180310`) vs. collapsing levels into one folder (e.g.,
    `FOO/A_B_C_D/V001/20180310`) depends on how likely it is that there will be
    more collections of the same type.

    *   If it is likely that there will be a new dataset with different values,
        use multiple levels (e.g., `FOO/E/F/G/V001/20180310`).
    *   If it is unlikely that there will be more datasets in the future, then
        it is okay to collapse levels.

    In case of multiple concurrently active versions, we might want to create
    two datasets: e.g., DATASET/current/foo and DATASET/201710/foo. They will
    point at the same data, and as newer versions are added, the
    DATASET/current/foo will be flipped to point at the current version. An
    example:
    [WDPA](../catalog/WCMC/)

*   `gee:type`

    Set `gee:type` via `ee_const.gee_type.*` matching the asset type. For
    `bigquery_table` datasets, see
    [guide_to_ingest_geospatial_data_into_bigquery.md](guide_to_ingest_geospatial_data_into_bigquery.md).

*   `gee:status`

    Optional lifecycle state (`'beta'`, `'deprecated'`, `'incomplete'`, or
    `'ready'`; omit when active). New datasets must set `'gee:status': 'beta'`
    until activation; starter templates in `catalog/TEMPLATE/` default to
    `'incomplete'` (which must not be linked in `catalog.jsonnet`).

*   `version`

    Version is the string containing the unique provider-created identifier of
    the dataset version. Examples: "C01", "2.4a". Prefer decimal strings without
    a leading `V` (for example, `'1.1'` for an ID ending in `v1_1`). See
    [Versioning and Deprecation](#versioning-and-deprecation).

*   `title`

    Title should be in the format "dataset acronym: decoded acronym". Example:
    "TRMM: Tropical Rainfall Measuring Mission". Titles appear as suggestions in
    search results, which dictates their format - specifically, this means we
    should make the first ~50 characters as unique as possible so that search
    results look distinct.

    Use the
    [title case](https://apastyle.apa.org/style-grammar-guidelines/capitalization/title-case)
    capitalization; that is, make almost all words capitalized except for minor
    words of three letters or fewer.

### Description Body

*   `description`

    Description is a free-form text with enough technical details about the
    dataset to enable the user to understand how to use the dataset and how it
    was constructed. The description should typically be between 1 and 4
    paragraphs long, with the first paragraph containing the most important
    information. Links should be constructed using the
    [Markdown syntax](https://www.markdownguide.org/cheat-sheet/).

    The description can be taken verbatim from the provider's documentation.
    However, there is no need to blindly follow the provider text: e.g., grammar
    and style should be corrected if needed. Superfluous non-technical text
    (e.g., "this is a revolutionary new dataset providing unparalleled access to
    underlying data") should be cut.

    The most important part is to mention all the usage limitations. You can
    load the associated paper and/or documentation into Gemini and ask it to
    list the limitations for the Earth Engine catalog entry (but verify the
    result makes sense).

    Do not include content in the description that duplicates text from other
    sections (examples, properties, etc). Define acronyms on first use, wrap
    bare URLs as Markdown links, and omit unreleased features or upstream source
    filenames.

Publications related to the data are documented using the
[Scientific Citation Extension](https://github.com/stac-extensions/scientific)

*   `sci:doi`

    The best bare DOI (`10.<digits>/...`, without `https://doi.org/` or
    `.html`/`.pdf` suffixes) that describes the *data*. Only use a research
    paper DOI if there is no dataset or data paper DOI.

    Example format: 10.5067/MODIS/MODOCGA.006

*   `sci:citation`

    The primary citation for the dataset itself. Prefer a dataset citation when
    one exists, and put supporting papers in `sci:publications`; use a research
    paper here only when there is no separate dataset citation. Use the APA
    citation format if known. You can find it if you search for an article on
    [Google Scholar](https://scholar.google.com/) and click the large quotation
    marks icon under the search result.

    If a DOI is present in the citation, use the following format:
    `[doi:10.1016/j.rse.2019.111493](https://doi.org/10.1016/j.rse.2019.111493)`.
    Include a resolvable DOI or URL if possible (do not use placeholders such as
    `"forthcoming"`), and verify that the DOI and title match this exact dataset
    rather than a copy-pasted sibling.

    A publication is highly recommended. The main exception is datasets released
    by statistical agencies (eg, TIGER data from census.gov). In other cases,
    reach out to the EE Data team to confirm that it is okay to include a
    dataset without a publication.

    Note: By default, the unit tests require a `sci:citation` value. Once you
    have confirmed with the EE Data team that in your case, it is okay to not
    have a publication, remove `ee_const.ext_sci` from `stac_extensions` so that
    the tests pass.

*   `sci:publications`

    Additional citations, if any. Omit the separate `doi` field on third-party
    methodology papers (keeping the DOI link inside `citation`), because catalog
    pages display every `sci:publications[].doi` under the dataset's DOIs tab as
    a dataset identifier.

*   `gee:categories`

    One or more categories from
    [this list](../checker/node/gee_categories.py).
    If more categories are needed, try to add them based on the
    [NASA GCMD keywords](https://gcmd.earthdata.nasa.gov/KeywordViewer/scheme/all/).

    Categories are added to keywords automatically, so there's no need to repeat
    them as keywords.

*   `keywords`

    List of strings that user might be expected to search for when they try to
    find this dataset or the subject matter of this dataset. Example: ['gfw',
    'wri', 'nasa']. Keywords must be lowercase and may contain letters, digits,
    hyphens, and underscores. We require each keyword to match at least two
    non-deprecated datasets by exact string, so match existing catalog
    spellings. For keywords conveying a quantity and a unit (such as 16 day or 8
    day), active catalog entries use an underscore and a singular unit
    (`16_day`, `8_day`, rather than `16day` or `16_days`); the public catalog
    site converts underscores to hyphens in tag URLs.

### Provider Information

Provider information is set in `providers`.

*   `ee.producer_provider(name, url)`

    * name: English-language name of the provider.
      Can be an acronym (e.g., NASA)
    * url: URL of the primary provider page describing the dataset

*   `ee.processor_provider(name, url)` (optional) for processing organizations,
    followed by `ee.host_provider(ee_const.ee_catalog_url + basename)` at the
    end of the list (where `basename = std.strReplace(id, '/', '_')`).

### Links

In most cases the link section is just:

```jsonnet
links: ee.standardLinks(prefix, id)
```

If there are extra links, append them to the standard links. The most common
reason is to have extra links to the source files, e.g.

```jsonnet
  links: ee.standardLinks(prefix, id) + [
    {
      rel: 'source',
      href: 'https://example.com/data/foo.zip',
    }],
```

The link types are defined in
[ee_const.rel](../catalog/earthengine_const.libsonnet).

They are:

*   `license` - Link to the SPDX license entry or text of a
      custom (`proprietary`) license.
*   `parent` - The catalog.json in the current directory.
*   `preview` - Link to a PNG preview image.
*   `related` - For things like the dataset examples
*   `root` - The top level catalog.json.
*   `self_rel` - A link to where the JSON file for this dataset lives.
*   `source` - Where to find the original data.
*   `cite_as` - DOI URL (`rel: 'cite-as'`).

For the [version extension](https://github.com/stac-extensions/version):

*   `latest` - The most recent dataset
*   `predecessor` - The dataset that is one version older
*   `successor` - The dataset that is one version newer

#### URL and DOI Conventions

*   Prefer `https://` over `http://` or `ftp://` whenever TLS is available, and
    never use root-relative paths such as `/earth-engine/...`.
*   Point provider, source, and documentation links to dataset-specific landing
    pages rather than generic organization homepages (watch for old URLs that
    return HTTP 200 after silently redirecting to a generic agency homepage).
*   Preserve `https://doi.org/<doi>` URLs rather than replacing them with
    dereferenced publisher landing URLs that may change over time.
*   When a provider domain retires, verify the specific replacement page on the
    active domain rather than doing a blind hostname swap.
*   For deprecated or archived versions, keep links pointing to that version's
    archive page instead of redirecting them to the newest release.
*   Never link to
    `https://code.earthengine.google.com/?scriptPath=Examples:Datasets/..._preview`:
    preview scripts are excluded from published Code Editor examples.

### Extent - Spatial / Temporal Metadata

There are two helper functions for defining the spatial temporal extent of a
dataset. For `start` and `end` time range arguments, use the ISO8601 standard
format with `Z` to specify UTC. Use `null` as the end time only for genuinely
ongoing `image_collection` datasets (other `gee:type` values require an explicit
end date unless listed in `ONGOING_DATASET_EXCEPTIONS` in
[`checker/node/extent.py`](../checker/node/extent.py)). The code generating STAC
JSON and HTML entries will look up the current end time when it runs.

```
YYYY-MM-DDTHH:MM:SSZ
```

STAC provides the ability to specify multiple bounding boxes and multiple time
ranges. Earth Engine always uses just one bounding box and one time range.

*   `extent_global(start, end)`

    For assets that effectively cover the entire planet.  e.g.

    ```jsonnet
    extent: ee.extent_global('2001-01-01T00:00:00Z', null),
    ```

*   `extent(xmin, ymin, xmax, ymax, start, end)`

    Give a custom bounding box in Longitude and Latitude in WGS84 EPSG:4326.
    e.g.

    ```jsonnet
    extent: ee.extent(3.35, 50.74, 7.24, 53.55,
                     '1985-01-01T00:00:00Z', '2012-01-01T00:00:00Z'),
    ```

Temporal extent notes:

*   The end timestamp is exclusive (for example, a dataset covering all of 2021
    uses `'2022-01-01T00:00:00Z'`), and `start == end` is valid for
    instantaneous snapshots.
*   For asset-level `system:time_start` and `system:time_end` timestamps needed
    by `.filterDate()`, see
    [adding_datasets.md](adding_datasets.md#data-normalization).

### `gee:interval` and `gee:min_zoom_level`

These optional fields go at the top level, not inside `summaries`:

*   `gee:interval`

    Temporal repetition for periodic collections (not allowed on `image` or
    `table` datasets). Example: 1 day, 30 minutes

*   `gee:interval.type`

    String, one of:

    *   'cadence' (all images have the same footprint; avoid on tiled or swath
        collections)
    *   'revisit_interval' (images have different footprints)
    *   'climatological_interval' (rare, used for climatologies)

*   `gee:interval.unit`

    String, one of 'minute', 'hour', 'day', 'month', 'year', or
    'custom_time_unit'

*   `gee:interval.interval`

    Number of temporal units

*   `gee:interval.name`

    String, required if 'unit'=='custom_time_unit'. Example: 'pentad'. Not
    rendered in the HTML catalog.

*   `gee:interval.description`

    String, required if 'unit'=='custom_time_unit'. Not rendered in the HTML
    catalog. Omit `gee:interval` on irregular or mixed-window collections and
    explain the schedule in `description` instead.

*   `gee:min_zoom_level`

    Legacy optional field specifying the Google Maps API zoom level below which
    the collection was hidden in the retired Earth Engine Explorer. Used to
    limit the number of assets shown on the map at the same time. For example,
    for Landsat min_zoom_level is 5.

## Versioning and Deprecation

Multi-version datasets use `ee_const.ext_ver` in `stac_extensions` and
[`catalog/versions.libsonnet`](../catalog/versions.libsonnet):

*   Put the ordered version list (oldest to newest) in a family
    `*_versions.libsonnet` file (for example,
    [`catalog/CSIC/CSIC_SPEI_versions.libsonnet`](../catalog/CSIC/CSIC_SPEI_versions.libsonnet))
    and pass it to `versions.libsonnet` to generate `version` and
    `version_links` (`latest-version`, `predecessor-version`,
    `successor-version`).
*   For unversioned datasets updated in place, either omit both `version` and
    `ee_const.ext_ver`, or include `ee_const.ext_ver` with
    `version: ee_const.version_unknown` (`'Unknown'`).
*   To deprecate a version:
    *   Include `ee_const.ext_ver`, `version` (use `ee_const.version_unknown`
        if unversioned), `'gee:status': 'deprecated'`, and append
        `' [deprecated]'` to `title`.
    *   When a replacement exists, include a `successor-version` link
        (typically alongside `latest-version` via `versions.libsonnet`;
        `latest-version` alone fails validation without a predecessor or
        successor link). Discontinued datasets with no replacement may omit
        version links.
    *   When a `versions.libsonnet` table contains duplicate version strings
        (for example, two `'2.0'` or `'Unknown'` entries), append
        `ee_const.version_deprecated_suffix` (`' (deprecated)'`) only to the
        map key for the deprecated entry, never directly in `version`.
*   Version links may point from a `deprecated` dataset to a `beta`
    replacement, but must not point to an `incomplete` dataset, and
    `latest-version` must not point to a `deprecated` dataset (enforced by
    `checker/tree/version_links.py`).
*   Deprecating a dataset keeps its STAC entry, catalog page, `.js` example, and
    `_preview.js` script active. For `table` FeatureView requirements by
    `gee:status`, see [`checker/node/examples.py`](../checker/node/examples.py),
    [`checker/node/feature_view.py`](../checker/node/feature_view.py), and
    [`checker/node/links.py`](../checker/node/links.py).

