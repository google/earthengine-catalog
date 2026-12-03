local id = 'projects/climate-and-sustainability/assets/gem-15_v1_1';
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
  title: 'GEM-15 v1.1: Near-Global Surface and Terrain Elevation Models (15m) (Experimental)',
  version: version,
  'gee:type': ee_const.gee_type.image_collection,
  description: |||
    Google's Near-Global Elevation Models at 15m (GEM-15) is an experimental
    (under review) near-global elevation dataset at 15m grid spacing derived
    from sub-meter optical stereo satellite imagery. The dataset is built from
    optical stereo imagery acquired through 2024 (primarily 2022&ndash;2024
    30cm Pl&eacute;iades Neo imagery, supplemented by WorldView-2/3/4,
    GeoEye-1, Pl&eacute;iades 1A/1B, and 1.5m SPOT stereo imagery), aggregating
    native 0.5m DSM reconstructions and bare-earth DTM predictions to 15m
    resolution.

    Alongside the primary 15m Digital Surface Model (`dsm`), GEM-15 includes
    within-cell elevation percentiles (`dsm_percentile_5`, `dsm_percentile_50`,
    `dsm_percentile_95`), sub-grid elevation standard deviation (`dsm_std`), and
    a bare-earth Digital Terrain Model (`dtm`).

    **Key Changes in v1.1 (from v1.0):**

    * **Multi-sensor 15m DTM model:** Uses Sentinel-1 C-band and NISAR L-band
      SAR data (2025&ndash;2026 backscatter and incidence angles) along with
      GEDI L2A spaceborne LiDAR (2019&ndash;2025, covering ~51.6&deg;S to
      51.6&deg;N), RGB imagery, and GEM-15 v1 elevations as inputs to an ML
      model predicting the bare-earth `dtm` layer. This reduces striping
      artifacts across dense forests and residual building footprints.
    * **Updated DSM layers:** Recomputes the `dsm` and DSM percentile bands
      using the updated bare-earth DTM to keep surface and terrain elevations
      consistent.
    * **Orbit-geometry destriping:** Destripes both the DSM and DTM along ALOS
      orbital tracks following
      [Elkhrachy (2026)](https://eartharxiv.org/repository/view/16205/)
      ([doi:10.31223/X5DV5N](https://doi.org/10.31223/X5DV5N)).
    * **EGM2008 vertical datum:** All elevation layers are referenced to the
      EGM2008 geoid vertical datum ([EPSG:3855](https://epsg.io/3855)).

    **Top-Level Benchmark Summary (Baseline / v1.0 / v1.1 in m; Baseline = Copernicus GLO-30 for DSM, FABDEM for DTM; v1.1 in bold):**

    | Surface | Benchmark | DRMSE (m) | NMAD (m) | RMSE (m) |
    |---|---|---|---|---|
    | DSM | Aerial LiDAR (9 datasets, ~100M px, pixel-weighted) | 3.97 / 3.38 / **3.36** | 1.56 / 1.52 / **1.46** | 4.63 / 5.03 / **4.45** |
    | DSM | Spaceborne GEDI (Global, all slopes) | 5.10 / 5.05 / **4.93** | 1.60 / 1.78 / **1.56** | 10.12 / 10.06 / **10.02** |
    | DSM | International GNSS CORS 2025 (Global, 4,071 stations) | 5.80 / 4.92 / **3.89** | 3.54 / 4.20 / **2.77** | 8.73 / 7.10 / **6.26** |
    | DTM | Aerial LiDAR (5 v1.0 preprint DTM datasets, 80.4M px) | 3.56 / 4.82 / **1.59** | 1.54 / 1.68 / **0.67** | 4.17 / 6.22 / **1.91** |
    | DTM | Aerial LiDAR (all 9 datasets, 100.1M px) | 3.40 / 4.69 / **1.55** | 1.49 / 1.74 / **0.69** | 4.22 / 6.40 / **2.20** |
    | DTM | Spaceborne GEDI (Global, all slopes) | 3.18 / 4.19 / **2.80** | 0.60 / 0.86 / **0.46** | 3.59 / 5.50 / **3.31** |

    Metrics: Debiased Root Mean Square Error (DRMSE), Normalized Median Absolute
    Deviation (NMAD), and Root Mean Square Error (RMSE); baselines are
    Copernicus GLO-30 and Forest And Buildings removed Copernicus DEM (FABDEM),
    and GNSS CORS refers to Global Navigation Satellite System Continuously
    Operating Reference Stations. The 5 v1.0 preprint DTM datasets correspond to
    the aerial LiDAR benchmarks in the EarthArXiv preprint linked below. Note:
    GEDI L2A is an input feature to the v1.1 DTM model (not an independent
    holdout), and the v1.1 DTM model was trained on CONUS USGS 3DEP 1m DTMs,
    which overlap the US NEON sites (non-US aerial LiDAR benchmarks are
    geographically out-of-region).

    * Explore the elevation layers interactively through the
      [GEM-15 Earth Engine App](https://climate-and-sustainability.projects.earthengine.app/view/gem-15).
    * Access the
      [Google Cloud Storage (GCS) COGs](https://storage.googleapis.com/climate-and-sustainability/gem-15_v1.1.0)
      (`gs://climate-and-sustainability/gem-15_v1.1.0`) and
      [STAC catalog](https://storage.googleapis.com/climate-and-sustainability/gem-15_v1.1.0/stac/catalog.json).
    * Find the evaluation code on
      [GitHub](https://github.com/google-research/google-research/tree/master/gem_15).
    * Read the preprint on
      [EarthArXiv](https://eartharxiv.org/repository/view/16034/)
      ([doi:10.31223/X55N75](https://doi.org/10.31223/X55N75)).

    All elevation layers report orthometric heights in meters referenced to the
    EGM2008 geoid vertical datum ([EPSG:3855](https://epsg.io/3855)) and are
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
      excludes Russia, China, Mongolia, Greenland, and Antarctica.
    * **Water masking and voids:** Water bodies (plus a 9m buffer), snow/ice,
      salt pans, and other low-texture surfaces (~1&ndash;3% of cells) are
      masked as no-data. A 50m maximum-difference filter against Copernicus
      GLO-30 is also applied during initial native DSM aggregation (final 15m
      pixels can still differ by more than 50m from GLO-30 in steep terrain or
      dense urban areas).
    * **Dense forest canopy:** Although multi-sensor refinement with Sentinel-1,
      NISAR, and GEDI substantially improves bare-earth `dtm` accuracy beneath
      dense forest canopy compared to v1.0, residual errors still occur because
      of errors in the `dsm` itself, as optical stereo matching is challenging
      over dense forests. In addition, some dense forest areas lack sufficient
      high-quality imagery and are masked out entirely (leaving occasional
      missing tiles, such as in parts of the Amazon).
    * **Absolute vertical accuracy:** Regional mean offsets relative to
      airborne lidar can still occur. Where absolute precision is critical,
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
        description: 'Digital Surface Model (mean of 2.5m bilinear native DSM within 15m cell, destriped and aligned, EGM2008)',
        'gee:units': units.meter,
      },
      {
        name: 'dsm_std',
        description: 'Standard deviation of 2.5m bilinear native DSM within 15m cell',
        'gee:units': units.meter,
      },
      {
        name: 'dsm_percentile_5',
        description: '5th percentile of 2.5m bilinear native DSM within 15m cell (destriped and aligned, EGM2008)',
        'gee:units': units.meter,
      },
      {
        name: 'dsm_percentile_50',
        description: '50th percentile (median) of 2.5m bilinear native DSM within 15m cell (destriped and aligned, EGM2008)',
        'gee:units': units.meter,
      },
      {
        name: 'dsm_percentile_95',
        description: '95th percentile of 2.5m bilinear native DSM within 15m cell (destriped and aligned, EGM2008)',
        'gee:units': units.meter,
      },
      {
        name: 'dtm',
        description: 'Bare-earth Digital Terrain Model (15m multi-sensor refined DTM with Sentinel-1, NISAR, and GEDI, destriped, EGM2008)',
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
  'sci:publications': [
    {
      citation: |||
        Elkhrachy, I. (2026). Inherited reference artefacts in Google's GEM-15:
        orbit-geometry diagnosis, destriping and slope-adaptive fusion,
        validated with ICESat-2 and airborne lidar in drylands. EarthArXiv
        [preprint].
        [https://eartharxiv.org/repository/view/16205/](https://eartharxiv.org/repository/view/16205/),
        [doi:10.31223/X5DV5N](https://doi.org/10.31223/X5DV5N)
      |||,
      doi: '10.31223/X5DV5N',
    },
  ],
  'gee:terms_of_use': |||
    This dataset is licensed under
    [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/) and requires the
    following attribution: "This dataset is produced by Google".
  |||,
}
