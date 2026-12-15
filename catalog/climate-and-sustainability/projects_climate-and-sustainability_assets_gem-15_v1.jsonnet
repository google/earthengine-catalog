local id = 'projects/climate-and-sustainability/assets/gem-15_v1';
local versions = import 'versions.libsonnet';
local version_table = import 'templates/gem_15_versions.libsonnet';

local subdir = 'climate-and-sustainability';

local ee = import 'earthengine.libsonnet';
local ee_const = import 'earthengine_const.libsonnet';
local spdx = import 'spdx.libsonnet';
local units = import 'units.libsonnet';
local version_config = versions(subdir, version_table, id);
local version = version_config.version;

local license = spdx.cc_by_4_0;

{
  stac_version: ee_const.stac_version,
  type: ee_const.stac_type.collection,
  stac_extensions: [
    ee_const.ext_eo,
    ee_const.ext_sci,
    ee_const.ext_ver,
  ],
  id: id,
  title: 'GEM-15 v1.0: Near-Global Surface and Terrain Elevation Models (15m) (Experimental) [deprecated]',
  'gee:status': 'deprecated',
  version: version,
  'gee:type': ee_const.gee_type.image_collection,
  description: |||
    Google's Near-Global Elevation Models at 15m (GEM-15) is an experimental
    (under review) near-global elevation dataset at 15m grid spacing derived
    from sub-meter optical stereo satellite imagery. The dataset is built from
    optical stereo imagery acquired through 2024 (primarily 2022&ndash;2024
    30cm Pl&eacute;iades Neo imagery, supplemented by WorldView-2/3/4,
    GeoEye-1, Pl&eacute;iades 1A/1B, and 1.5m SPOT stereo imagery), aggregating
    native 0.5m DSM reconstructions and 1.0m DTM predictions to 15m resolution.

    Alongside the primary 15m Digital Surface Model (`dsm`), GEM-15 includes
    within-cell elevation percentiles (`dsm_percentile_5`, `dsm_percentile_50`,
    `dsm_percentile_95`), sub-grid elevation standard deviation (`dsm_std`), and
    a bare-earth Digital Terrain Model (`dtm`) predicted at 1.0m resolution
    using a deep learning model prior to aggregation.

    * Explore the elevation layers interactively through the
      [GEM-15 Earth Engine App](https://climate-and-sustainability.projects.earthengine.app/view/gem-15).
    * Access the
      [Google Cloud Storage (GCS) COGs](https://storage.googleapis.com/climate-and-sustainability/gem-15)
      (`gs://climate-and-sustainability/gem-15`) and
      [STAC catalog](https://storage.googleapis.com/climate-and-sustainability/gem-15/stac/catalog.json).
    * Find the evaluation code on
      [GitHub](https://github.com/google-research/google-research/tree/master/gem_15).
    * Read the preprint on
      [EarthArXiv](https://eartharxiv.org/repository/view/16034/)
      ([doi:10.31223/X55N75](https://doi.org/10.31223/X55N75)).

    All elevation layers report orthometric heights in meters referenced to the
    EGM96 geoid vertical datum ([EPSG:5773](https://epsg.io/5773)) and are
    projected in local UTM zones at 15m pixel resolution.

    **Possible Uses:**

    * **Flood and inundation modeling:** Using the 15m bare-earth `dtm` and
      `dsm` layers for watershed, flow and inundation modeling. 
    * **Canopy and building height estimation:** Combining `dsm_percentile_95`
      (or `dsm`) with `dtm` to estimate above-ground building and forest canopy
      heights (`dsm - dtm`) and local vertical variability (`dsm_std`). Note
      that super-tall (~>50m) buildings are often not captured well due to
      stereo limitations.
    * **Topographic analysis:** Using the 15m elevation layers for satellite
      imagery orthorectification and slope or aspect calculation.

    **Limitations:**

    * **Multi-temporal imagery:** Tiles are constructed from multi-view imagery
      across three sensor tiers: 63.2% of mapped tiles use 2022&ndash;2024 30cm
      Pl&eacute;iades Neo imagery, 24.4% use other sub-meter sensors
      (WorldView-2/3/4, GeoEye-1, Pl&eacute;iades 1A/1B), and 12.4% use 1.5m
      SPOT imagery. Temporal transitions can appear along acquisition
      boundaries.
    * **Coverage exclusions:** Coverage spans latitudes 60&deg;S to 84&deg;N and
      excludes Russia, China, Mongolia, Greenland, and Antarctica. India data is
      offset (with the offsets tapering off outside India's border over tens of
      kilometers) to comply with India Geospatial regulations.
    * **Water masking and voids:** Water bodies (plus a 9m buffer), snow/ice,
      salt pans, and other low-texture surfaces (~1&ndash;3% of cells), and
      pixels differing by more than 50m from Copernicus GLO-30 are masked as
      no-data.
    * **Dense forest canopy:** Because the elevations are derived from optical
      stereo imagery rather than LiDAR, bare-earth `dtm` accuracy is lower in
      dense forests where the ground is not visible from above.
    * **Absolute vertical accuracy:** Regional mean offsets of several meters
      relative to airborne lidar occur (-4.8 m to +1.9 m across the
      validation regions in the paper). Where absolute precision is critical,
      debias against local control.
  |||,
  license: license.id,
  links: ee.standardLinks(subdir, id) + version_config.version_links,
  'gee:categories': ['elevation-topography'],
  keywords: [
    'dem',
    'elevation',
    'google',
    'height',
    'ml',
    'topography',
  ],
  providers: [
    ee.producer_provider('Google Research', 'https://research.google/'),
    ee.host_provider(version_config.ee_catalog_url),
  ],
  extent: ee.extent(-179.0,
                    -61.0,
                    180.0,
                    84.0,
                    '2025-01-01T00:00:00Z',
                    '2025-01-01T00:00:00Z'),
  summaries: {
    gsd: [
      15.0,
    ],
    'eo:bands': [
      {
        name: 'dsm',
        description: 'Digital Surface Model (mean of 2.5m bilinear native DSM within 15m cell)',
        'gee:units': units.meter,
      },
      {
        name: 'dsm_std',
        description: 'Standard deviation of 2.5m bilinear native DSM within 15m cell',
        'gee:units': units.meter,
      },
      {
        name: 'dsm_percentile_5',
        description: '5th percentile of 2.5m bilinear native DSM within 15m cell',
        'gee:units': units.meter,
      },
      {
        name: 'dsm_percentile_50',
        description: '50th percentile (median) of 2.5m bilinear native DSM within 15m cell',
        'gee:units': units.meter,
      },
      {
        name: 'dsm_percentile_95',
        description: '95th percentile of 2.5m bilinear native DSM within 15m cell',
        'gee:units': units.meter,
      },
      {
        name: 'dtm',
        description: 'Bare-earth Digital Terrain Model (mean of 2.5m bilinear native DTM within 15m cell)',
        'gee:units': units.meter,
      },
    ],
    'gee:visualizations': [
      {
        display_name: 'Digital Surface Model (DSM)',
        lookat: {
          lon: 2.165,
          lat: 41.395,
          zoom: 14,
        },
        image_visualization: {
          band_vis: {
            min: [
              20.0,
            ],
            max: [
              100.0,
            ],
            bands: [
              'dsm',
            ],
            palette: [
              'fadd67',
              'b8b257',
              '7ca88f',
              '4aa4ca',
              '3869d1',
              '6f5bc8',
              'b862b0',
              'bc3a6b',
              'cb3438',
              'f08429',
              'fbd227',
            ],
          },
        },
      },
    ],
  },
  'sci:doi': '10.31223/X55N75',
  'sci:citation': |||
    Batchu, V. V., Neumann, M., Li, T., Allen, B., Zhang, J., & Van Arsdale, C.
    (2026). GEM-15: Global surface and terrain elevation models (15 meters) from
    sub-meter optical stereo imagery. EarthArXiv [preprint].
    [https://eartharxiv.org/repository/view/16034/](https://eartharxiv.org/repository/view/16034/),
    [doi:10.31223/X55N75](https://doi.org/10.31223/X55N75)
  |||,
  'gee:terms_of_use': |||
    This dataset is licensed under
    [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/) and requires the
    following attribution: "This dataset is produced by Google".
  |||,
}
