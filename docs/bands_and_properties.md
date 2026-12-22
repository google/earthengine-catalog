# Earth Engine Catalog Bands, GSD, and Properties

### Image Datasets

If the dataset is for just a single image, we would set the following attributes
in the `summaries` section:

*   `eo:bands`

    See [Band](#band).

*   `gee:schema`

    See [Property](#property).

*   `gsd`

    Ground sample distance (pixel size) in meters. If non-empty, applies
    to all bands. See [GSD](#gsd).

### Image Collection Datasets

If the dataset contains an image collection, we would set the following
attributes in the `summaries` section:

*   `eo:bands`

    See [Band](#band).

*   `gee:schema`

    Properties of individual assets in the collection. See
    [Property](#property).

*   `gsd`

    See [GSD](#gsd).

#### Band

Information about a raster band. The `minimum`, `maximum`, and
`gee:estimated_range` fields are in the `summaries` section keyed under the
exact band name (quote hyphenated band names as string keys rather than
replacing `-` with `_`). List the exact native band names present on the live
asset in live asset order. A single band may use at most one of `gee:bitmask`,
`gee:classes`, or `gee:scale`/`gee:offset`.

*   `name`

    String, band id that is used in Earth Engine.

*   `description`

    English-language description of the band. Most of the time should be taken
    from the provider description verbatim. Never put `'---'` as a placeholder
    (Markdown renders it as a horizontal rule). For mask or flag bands, state
    polarity explicitly (for example, whether `0` or `1` means valid).

*   `gee:units`

    Provider-specified units. Leave empty for categorical data, bitmasks, or
    dimensionless values. Avoid hardcoding raw strings for standard units.
    Import and use constants from the
    [`units.libsonnet`](../catalog/units.libsonnet) library (e.g.,
    `units.percent` instead of `'%'`; use `units.mole_fraction` rather than
    `'mol/mol'`). Adding a brand-new unit requires updating both
    `catalog/units.libsonnet` and [`checker/units.py`](../checker/units.py).
    For a fraction (between 0 and 1), use `units.unspecified_fraction` (unless a
    more specific fraction is present in `units.libsonnet`). For a percentage
    (between 0 and 100), use `units.percent`.

*   `gee:scale`

    The scale to apply to stored values to get the physical value (before
    applying offset). Also known as "gain".

    Omit if equal to `1` or if we already apply the scale in a computed
    collection (a Google-managed derived collection that computes band values on
    the fly from a raw ingested collection); instead, mention that it's already
    applied in `description`.

*   `gee:offset`

    The offset to apply to stored values to get the physical value (after
    applying scale). Also known as "bias".

    Omit if equal to `0` or if we already apply the offset in a computed
    collection (instead, mention that it's already applied in `description`).

    Because Earth Engine does not automatically apply `gee:scale` or
    `gee:offset` when reading pixels unless a computed collection is used, band
    Range Objects (`minimum`/`maximum`) and visualization `min`/`max` (when
    `gain` and `bias` are unset) must use **raw unscaled stored values**.

*   `gee:classes`

    For categorical (usually landcover) maps, the list of all possible
    categorical values (prefer `gee:classes` over Markdown class tables, and
    omit masked nodata or fill values).

*   `gee:classes.value`

    Numerical pixel value.

*   `gee:classes.color`

    Color for RGB visualization of the value (lowercase CSS color name or
    6/8-character hex string without a leading `#`; do not mix hex strings and
    color names within a band).

*   `gee:classes.description`

    English-language name of the class. For example: "Forest", "Wheat".

*   `gee:wavelength`

    Provider-supplied string describing the wavelength or wavelength range of
    observational bands. Examples: "0.43 - 0.45 µm", "5.405 GHz (C-Band)",
    "2506.4800 nm". Standard STAC numeric fields `center_wavelength` and
    `full_width_half_max` (in µm) and SAR `gee:polarization` (`'HH'`, `'HV'`,
    `'VH'`, `'VV'`) are also supported.

*   `minimum`

    Provider-supplied or estimated min valid value of the band. Might be
    different from the data type min.

*   `maximum`

    Provider-supplied or estimated max valid value of the band. Might be
    different from the data type max.

*   `gee:estimated_range`

    True if the minimum/maximum values are estimated (not coming from the
    provider).

    Simple script for calculating minimum and maximum values of single images
    and exporting them to Google Drive:

    ```js
    var image = ee.Image('USGS/GMTED2010');
    var world = ee.Geometry.Polygon([-180, 90, -180, -90, 180, -90, 180, 90],
        null, false);
    var fc = ee.FeatureCollection(ee.Feature(null, image.reduceRegion({
      reducer: ee.Reducer.minMax(),
      geometry: world,
      maxPixels: 1e14,
      tileScale: 1})));
    Export.table.toDrive(fc, 'USGS_GMTED2010', 'test')
    ```

    Script for calculating minimum and maximum values of image collections and
    exporting them to Google Drive. If even the batch task times out, filter the
    collection by date.

    ```js
    var coll = ee.ImageCollection('TOMS/MERGED');
    var world = ee.Geometry.Polygon([-180, 90, -180, -90, 180, -90, 180, 90],
        null, false);
    var reduceImage = function(im) {
      return ee.Feature(null, im.reduceRegion({
      reducer: ee.Reducer.minMax(),
      geometry: world,
      maxPixels: 1e14,
      tileScale: 1}));
    };
    var band_names = ee.Image(coll.first()).bandNames().getInfo();
    var columns = [];
    for (var i in band_names) {
      columns.push(band_names[i] + '_min');
      columns.push(band_names[i] + '_max');
    }
    var minmax = ee.FeatureCollection(coll.map(reduceImage)).reduceColumns(
    ee.Reducer.min().combine(ee.Reducer.max()).forEach(band_names), columns)
    print(minmax)
    // or, if it takes too long.
    // Export.table.toDrive(ee.FeatureCollection([ee.Feature(null, minmax)]),
    // 'TOMS_MERGED', 'test');
    ```

    Script for obtaining the coordinates of minimum and maximum values (useful
    when they seem to be off):

    ```js
    // For multi-band images, call .select('<band>') first (1 band only).
    var image = ee.Image('USGS/GMTED2010');
    var world = ee.Geometry.Polygon([-180, 90, -180, -90, 180, -90, 180, 90],
        null, false);

    image = image.addBands(ee.Image.pixelLonLat());
    var reducer = ee.Reducer.min(3).setOutputs(["min", "min_lon", "min_lat"])
     .combine(ee.Reducer.max(3).setOutputs(["max", "max_lon", "max_lat"]),
     null, true);

    var fc = ee.FeatureCollection(ee.Feature(null, image.reduceRegion({
      reducer: reducer,
      geometry: world,
      maxPixels: 1e14})));
    Export.table.toDrive(fc, 'USGS_GMTED2010', 'test')
    ```

    Here is a script for calculating a geometry "hole" around areas with strange
    values. The "diff" variable should be used instead of "world" when
    re-calculating minimum and maximum values.

    ```js
    var image = ee.Image('USGS/GMTED2010');
    var world =  ee.Geometry.Polygon([-180, 90, -180, -90, 180, -90, 180, 90],
        null, false);
    var hole = ee.Geometry.Polygon([179.3, -16.5, 179.5, -16.5, 179.5, -16.8,
        179.3, -16.8], null, false);
    var diff = world.difference(hole,
        ee.ErrorMargin(0.1, 'projected'),
        'epsg:4326');
    ```

*   `gee:bitmask`

*   `gee:bitmask.total_bit_count`

    Total bits in bitmask.

*   `gee:bitmask.bitmask_parts`

*   `gee:bitmask.bitmask_parts.description`

    Meaning of the bit pattern.

*   `gee:bitmask.bitmask_parts.first_bit`

    0-based index of the lowest bit.

*   `gee:bitmask.bitmask_parts.bit_count`

    Number of bits in the pattern.

*   `gee:bitmask.bitmask_parts.values`

    Explanation for possible bit values.

*   `gee:bitmask.bitmask_parts.values.value`

    Integer value.

*   `gee:bitmask.bitmask_parts.values.description`

    Meaning of the value.

#### GSD

Required for all raster datasets (`image`, `image_collection`, and `folder`
datasets with `eo:bands`). The value of ground sample distance, that is, pixel
size in meters. (This field is commonly but incorrectly called "resolution".) If
the source image uses degrees, convert to meters by multiplying by 111,000 (one
degree at the equator is ~111 km). For example, record a 0.5 degree pixel size
as 55500 meters, and round converted values like `27798.75` to realistic
precision (`28000`).

Specify `gsd` in exactly one place (never in both `summaries` and `eo:bands`):

*   When all bands share one pixel size, set `gsd` once under `summaries` as a
    one-element array (`[30]`) for square pixels or a two-element `[x, y]` array
    when X and Y pixel sizes differ (do not repeat identical per-band values).
*   When bands have different pixel sizes, omit `summaries.gsd` and set a scalar
    `gsd` on every band entry in `eo:bands`.

### Table Datasets

If the dataset is a table or BigQuery table, add a `gee:schema` section under
`summaries` (`folder` datasets must include either `eo:bands` with
`ee_const.ext_eo` and `gsd`, or `gee:schema`). For Earth Engine tables, the
default geometry column is assumed present unless a `GEOMETRY` column is listed
explicitly (such as on `bigquery_table`). It contains Property tuples - see
[Property](#property).

For standard asset-level temporal properties (`system:time_start`,
`system:time_end`) needed by `.filterDate()`, see
[Data normalization](adding_datasets.md#data-normalization).

## Property

Description of a single property in `gee:schema` (use `gee:schema` for both
image properties and table columns). For `image_collection` datasets, list only
properties present on **individual child images** (omit collection-level
container properties such as `version` and internal export timestamps).

*   `name`

    A string with the property name that can be used in Earth Engine.

*   `description`

    English-language description of the property. Most of the time should be
    taken from the provider description verbatim.

*   `type`

    Set via lowercase `ee_const.var_type.*` keys in
    [`earthengine_const.libsonnet`](../catalog/earthengine_const.libsonnet),
    which resolve to their uppercase STAC type names (`record` and `record_list`
    are for `bigquery_table` only).

*   `units`

    Provider-specified units (unlike `eo:bands`, which uses `gee:units`; not
    allowed when `type` is `STRING`). See [Band](#band) for importing from
    `catalog/units.libsonnet` and adding brand-new units. Schema values must be
    in [`checker/units.py`](../checker/units.py) and within the unit length
    limit in [`checker/node/schema.py`](../checker/node/schema.py). To enable an
    existing band-only constant from `catalog/units.libsonnet` (such as
    `units.volume` or `units.tonnes_per_hectare`), move its string from
    [`checker/node/eo_extension.py`](../checker/node/eo_extension.py) into
    `checker/units.py` (subject to the same length limit).

Note: Range metadata (`minimum`, `maximum`, and `gee:estimated_range`) is
currently supported only for raster bands, not for `gee:schema` properties.

