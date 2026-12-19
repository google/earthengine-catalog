# Earth Engine Catalog Visualizations, FeatureViews, and Scripts

## Example Code and Thumbnail Images

### Example Code

Datasets must have example code which demonstrates the dataset usage. This
JavaScript code must:

*   be in a file that has the same base name as the STAC jsonnet file,
*   be in the `examples` directory, and
*   have the extension `.js`.

For example, the demo code for
[CGIAR/SRTM90_V4](../catalog/CGIAR/CGIAR_SRTM90_V4.jsonnet)
must be in the file
[examples/CGIAR/CGIAR_SRTM90_V4.js](../examples/CGIAR/CGIAR_SRTM90_V4.js).

### Thumbnail Images

Each dataset requires a thumbnail image (64x64) and sample png image (256x256).
The sample image should be defined by a preview script written in JavaScript.

#### Guidelines on creating the preview scripts:

*   The script should be located at
    `examples/<provider>/<dataset_id>_preview.js`
    and should be as similar as possible to the dataset's Code Editor example
    [script](#example-code).

*   Center on something recognizable (e.g., a continent)

*   Try to show a clean visualization. Use a mean or median if individual data
    is too messy/noisy. Avoid missing pixels.

*   Ensure that parts of the image are not transparent. The underlying Google
    Maps base layer should not show in the no-data areas, even if these area are
    over ocean. If the dataset layer does not cover the entire image, add a
    [gray layer](../examples/UN/UN_Geodata_BNDA_simplified_current_preview.js)
    or a simplified water and land
    [background](../examples/WRI/WRI_Aqueduct_Water_Risk_V4_baseline_annual_preview.js).

*   Either try to match the provider's visualization or use something
    representative to illustrate the nature of the data.

*   Don't zoom so far that individual pixels are visible.

*   Scripts should be relatively simple and deterministic. Avoid using GetInfo()
    and importing palettes.

*   The preview should look visually nice. Try to find a view that, if printed,
    would be an acceptable picture to display on a wall.

*   The following template can be adapted to create the preview script. Update
    the region of interest, and consider updating the CRS.

    ```js
    ...
    var visParams = {
      min: ...,
      max: ...,
      bands: ...,
    };
    var roi = ee.Geometry.Rectangle(...);
    var sampleImage = ...; // e.g., dataset.filterBounds(roi).mosaic();

    var pixels = 256;

    var imageParams = {
      dimensions: [pixels, pixels],
      region: roi,
      crs: 'EPSG:4326',
      format: 'png',
    };

    var thumbnailImage = sampleImage.visualize(visParams);

    print(ui.Thumbnail({
      image: thumbnailImage,
      params: imageParams,
    }));
    ```

### Dataset Visualization

Default set of visualization parameters used when displaying a dataset. They are
not used by any EE tools, but can be used by external STAC browsers.

Parameters usable in
[EE visualizations](https://developers.google.com/earth-engine/image_visualization)

*   `gee:visualizations`

    Must contain `image_visualization`, `table_visualization`,
    `polygon_visualization`, or `visualize_as`, depending on the asset type.
    Also contains coordinates in the `lookat` field.

*   `display_name`

    Display name for the visualization layer. For example, if we create a
    visualization for Landsat 7 using bands 321, then the name can be "Landsat 7
    RGB (B3 B2 B1)".

#### `image_visualization`

Parameters used to display an Image or ImageCollection visualization.

*   `band_vis`

    Contains a `bands` list (1 or 3 band names) and optional parameters from
    [Band Visualization](#band-visualization). For multiple single-band views,
    add separate entries to `gee:visualizations`.

    The visualization script:

    ```js
    var image_collection = ee.ImageCollection('OREGONSTATE/PRISM/ANm');
    Map.addLayer(image_collection, {
      bands: ['ppt'], min: 0, max: 300,
      palette: ['red', 'yellow', 'green', 'cyan', 'purple'],
    }, 'Precipitation');
    ```

    The equivalent `band_vis`:

    ```jsonnet
    band_vis: {
      bands: ['ppt'],
      min: [0.0],
      max: [300.0],
      palette: ['red', 'yellow', 'green', 'cyan', 'purple'],
    },
    ```

#### `table_visualization`

`table_visualization` contains all the required parameters to display a sample
visualization of a table. Parameters color, fill_color, point_size, point_shape,
width should be used like this:

```js
Map.addLayer(table.style({color:'red', fillColor: 'blue', width:100}));
```

*   `color`

    Color name or RGB hex code for the feature (supports opacity, e.g.:
    'FF000088' for 50% transparent red).

*   `fill_color`

    The color for filling polygons and point shapes. Defaults to 'color' at
    opacity 0.66.

*   `width`

    The default line width for lines and outlines for polygons and point shapes.

*   `point_size`

    The default size in pixels of the point markers.

*   `point_shape`

    The default shape of the marker to draw at each point location. One of:
    circle, square, diamond, cross, plus, pentagram, hexagram, triangle,
    triangle_up, triangle_down, triangle_left, triangle_right, pentagon,
    hexagon, star5, star6. This argument also supports the following Matlab
    marker abbreviations: o, s, d, x, +, p, h, ^, v, <, >.

#### `polygon_visualization`

Shades polygons by a numeric property.

*   `property_name`

    Name of the desired polygon property to display.

*   `property_vis`

    Visualization parameters for the selected property.

Here is a simple visualization script for GLIMS:

```js
var c = ee.FeatureCollection('GLIMS/2016');
Map.addLayer(ee.Image().float().paint(c, "area"),
    {min:0, max:10, palette: 'blue,cyan,green'}, 'Glacial Area');
Map.setCenter(6.2, 45, 12);
```

For the script above the equivalent `polygon_visualization` is:

```jsonnet
polygon_visualization: {
  property_name: 'area',
  property_vis: {min: [0], max: [10], palette: ['blue', 'cyan', 'green']},
},
```

#### Band Visualization

Sometimes we may want to provide individual band visualization parameters for
image visualizations. Numeric parameters below are lists, even for a single
value.

*   `min`

    Value to map to 0

*   `max`

    Value to map to 255

*   `gamma`

    Gamma correction factor.

*   `gain`

    Number by which to multiply each pixel value. 1 if not set.

*   `bias`

    Number to add to each value (after multiplying by gain). 0 if not set.

*   `palette`

    List of CSS-style color strings (single-band images only).

#### Coordinates

Required lat/lon/zoom to center a visualization on (except for `visualize_as`).
These should approximate the center of the thumbnail.

*   `lookat.lon`

    Longitude of the center of the thumbnail.

*   `lookat.lat`

    Latitude of the center of the thumbnail.

*   `lookat.zoom`

    Zoom used for making the thumbnail.

### FeatureView Parameters

*   FeatureView parameters

    Ingestion parameters for the corresponding
    [`FeatureView`](https://developers.google.com/earth-engine/guides/featureview_overview)
    asset, required unless skipped below. The main parameters are:

    *   `max_features_per_tile`, which is an integer between 150 and 16,000;
    *   `thinning_strategy`, which is either "HIGHER_DENSITY" or
        "GLOBALLY_CONSISTENT";
    *   `thinning_ranking`, which is a list of strings representing the thinning
        ranking rules; and
    *   `z_order_ranking`, which is a list of strings representing the z-order
        ranking rules.

    It can require a bit of experimentation getting these values right and
    making the dataset look as close to the original as possible, but the
    ingestion-time parameters can be tweaked later on, after which `FeatureView`
    will be automatically regenerated.

    Generally, starting with

    ```
    {
      max_features_per_tile: 2000,
      thinning_strategy: 'HIGHER_DENSITY'
    }
    ```

    is a safe bet. You'll have to compare the FeatureView against the
    FeatureCollection to see how bad the effects of thinning are at lower zoom
    levels (0 to 7).

    Depending on the dataset, you might need to tune `max_features_per_tile`.
    Datasets that are dense or contiguous usually look bad with low
    `max_features_per_tile`. Beware of increasing this value too high because it
    can cause tile timeouts at low zoom levels.

    Next set the thinning and z-order rankings. For detailed instructions, see
    [the external FeatureView Optimization guide](https://developers.google.com/earth-engine/guides/featureview_optimization).

    Set top-level `"gee:skip_featureview_generation": true` (outside
    `summaries`) for `bigquery_table` datasets, or to skip feature view
    generation in case of errors.

