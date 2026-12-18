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

    Properties of individual assets in the collection. See [Property](#property)

#### Band

Information about a raster band. The `minimum`, `maximum`, and
`gee:estimated_range` fields are in the `summaries` section keyed under the band
name.

*   `name`

    String, band id that is used in Earth Engine.

*   `description`

    English-language description of the band. Most of the time should be taken
    from the provider description verbatim.

*   `gee:units`

    Provider-specified units. Leave empty for categorical data, bitmasks, or
    dimensionless values. Avoid hardcoding raw strings for standard units.
    Import and use constants from the `units.libsonnet` library (e.g.,
    `units.percent` instead of `'%'`). For a fraction (between 0 and 1), use
    `units.unspecified_fraction` (unless a more specific fraction is present in
    `units.libsonnet`). For a percentage (between 0 and 100), use
    `units.percent`.

*   `gee:scale`

    The scale to apply to stored values to get the physical value (before
    applying offset). Also known as "gain".

    Do not list if we already apply the scale in a computed collection. Instead,
    mention that it's already applied in the description field.

*   `gee:offset`

    The offset to apply to stored values to get the physical value (after
    applying scale). Also known as "bias".

    Do not list if we already apply the offset in a computed collection.
    Instead, mention that it's already applied in the description field.

*   `gee:classes`

    For categorical (usually landcover) maps, the list of all possible
    categorical values.

*   `gee:classes.value`

    Numerical pixel value.

*   `gee:classes.color`

    Color for RGB visualization of the value.

*   `gee:classes.description`

    English-language name of the class. For example: "Forest", "Wheat".

*   `gee:wavelength`

    Provider-supplied string describing the wavelength or wavelength range of
    observational bands. Examples: "0.43 - 0.45 µm", "5.405 GHz (C-Band)",
    "2506.4800 nm"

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
    // Export.table.toDrive(ee.FeatureCollection([ee.Feature(null, minmax)]),\\
    // 'TOMS_MERGED', 'test');
    ```

    Script for obtaining the coordinates of minimum and maximum values (useful
    when they seem to be off):

    ```js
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

The value of ground sample distance, that is, pixel size in meters. (This field
is commonly but incorrectly called "resolution".) If the source image uses
degrees, convert to meters by multiplying by 111,000 (one degree at the equator
is ~111 km). For example, a 0.5 degree pixel size should be recorded as 55500
meters.

If X and Y pixel sizes are the same (the most common case), this is a
one-element array, otherwise it's a two-element array.

### Table Datasets

If the dataset is a table or BigQuery table, we would add a `gee:schema` section
under `summaries`. It contains Property tuples - see [Property](#property).

### Standard Temporal Properties

For both `ImageCollection` and `FeatureCollection` assets, ensure that the
individual assets have their temporal bounds set to support date-based filtering
via `.filterDate()`:

*   `system:time_start`: Epoch timestamp in milliseconds representing the start
    of the observation period.
*   `system:time_end`: Epoch timestamp in milliseconds representing the end of
    the observation period.

## Property

Description of a single property in `gee:schema`.

*   `name`

    A string with the property name that can be used in Earth Engine.

*   `description`

    English-language description of the property. Most of the time should be
    taken from the provider description verbatim.

*   `type`

    String, one of STRING, INT, DOUBLE, STRING_LIST, INT_LIST, DOUBLE_LIST,
    GEOMETRY, DATETIME (plus RECORD and RECORD_LIST for bigquery_table).

*   `units`

    Provider-specified units. Import and use constants from the
    `units.libsonnet` library (e.g., `units.percent`, `units.count`) instead of
    hardcoding raw strings. When adding new constants, common SI abbreviations
    can be used, e.g., "mm" for "millimeter".

