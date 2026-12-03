local id = 'projects/global-wetland-watch/assets/results/multiannual/v1';
local version = '1';

local ee_const = import 'earthengine_const.libsonnet';
local ee = import 'earthengine.libsonnet';
local spdx = import 'spdx.libsonnet';
local units = import 'units.libsonnet';
local gww = import 'gww.libsonnet';

local subdir = gww.subdir;
local license = spdx.cc_by_4_0;
local basename = std.strReplace(id, '/', '_');
local self_ee_catalog_url = ee_const.ee_catalog_url + basename;

{
  id: id,
  title: 'Global Wetland Watch Multiannual Wetland Typology v' + version,
  version: version,
  description: |||
    The multiannual wetland typology aggregates the annual wetland typology
    (`projects/global-wetland-watch/assets/results/annual/v1`) over 3-year and
    5-year windows between 2017 and 2025 at 10 m resolution. It represents the
    maximum wetland extent and the dominant wetland type in each window: a
    pixel is included if it was mapped as wetland in at least one year, and
    its class is the most frequent wetland class over those years.

    In addition to the typology (`mode_class`), further bands describe model
    confidence and how persistently each pixel was mapped as wetland over the
    window.

    Each image covers one window, identified by the `period` image property
    (e.g. `'2023-2025'`). The 3-year windows are 2017&ndash;2019,
    2020&ndash;2022 and 2023&ndash;2025; the 5-year windows are
    2017&ndash;2021, 2019&ndash;2023 and 2021&ndash;2025. Filter on `period`
    before mosaicking so that overlapping windows are not mixed.

    Full methods are described in
    [Druce et al. (2026)](https://doi.org/10.5281/zenodo.24711986).

    This dataset was produced using these third-party datasets: the
    AlphaEarth Foundations Satellite Embedding dataset ("The AlphaEarth
    Foundations Satellite Embedding
    [dataset](https://developers.google.com/earth-engine/datasets/catalog/GOOGLE_SATELLITE_EMBEDDING_V1_ANNUAL)
    is produced by Google and Google DeepMind."); modified Copernicus Sentinel
    data (2017&ndash;2025); the Copernicus DEM GLO-30 water body mask
    (produced using Copernicus WorldDEM-30 &copy; DLR e.V. 2010-2014 and &copy; Airbus
    Defence and Space GmbH 2014-2018 provided under COPERNICUS by the European
    Union and ESA; all rights reserved); CORINE Land Cover 2018 (contains
    modified Copernicus Land Monitoring Service information); and OSM Water
    Layer v2.0 (data &copy; OpenStreetMap contributors). Seed regions for
    open-water types were also adapted from the SWOT River Database (SWORD)
    v16 ([Altenau et al., 2023](https://doi.org/10.5281/zenodo.10013982)),
    GLAKES ([Pi et al., 2022](https://doi.org/10.5281/zenodo.7016548)) and the
    Global Dam Watch database v1.0
    ([Lehner et al., 2024](https://doi.org/10.6084/m9.figshare.25988293.v1)),
    each licensed under
    [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The full list
    of datasets used for training labels and seed regions is given in
    Supplementary Table S1 of Druce et al. (2026).

    **Possible Uses:**

    * **Reporting under multilateral environmental agreements:** As an initial
      spatial baseline for national wetland inventories and reporting under
      the Ramsar Convention, the Convention on Biological Diversity and
      Sustainable Development Goal 6; formal national reporting requires
      national validation and review.
    * **Choosing a period:** Selecting the windows that suit a wetland type
      or reporting cycle, with less influence from single wet or dry years.
    * **Wetland persistence:** Separating permanent wetlands from
      intermittent ones using the frequency bands.

    **Limitations:**

    * **Maximum extent:** A single wetland year is enough for inclusion, so
      the extent includes wetlands expressed only in wet years.
    * **Temporal aggregation:** The dominant class hides changes within a
      window; use the annual typology for individual years.
    * **Accuracy:** Accuracy was assessed only for the 2021&ndash;2025
      5-year product, with a global reference sample. The results support
      global reporting of wetland extent and of the four reporting
      categories (coastal, inland palustrine, inland open water and
      artificial; listed per class in the `mode_class` band table). Mapped
      global wetland area (13.39 million km&sup2;) is below the sample-based
      estimate (14.80 &plusmn; 1.77 million km&sup2;), with about 2 million
      km&sup2; of wetland estimated as omitted (the least precise part of
      the assessment, resting on 5 of 302 non-wetland reference points).
      Individual types are best used to locate wetland of a given type, with
      attention to confusion between related types: mapped areas
      over-represent some types, such as permanent marsh, and
      under-represent others, such as bog and fen, and the artificial
      category is under-represented by about a third. See Druce et al.
      (2026) for accuracies by category and type.
    * **Area estimates:** For global area figures, use the sample-based
      estimates in Table 3 of Druce et al. (2026) rather than pixel counts,
      which do not account for map errors. Regional and national estimates
      are not covered by the global reference sample and need their own
      reference data.
    * **Known errors:** Some open sea (about 0.06 million km&sup2; in the
      2021&ndash;2025 product) is mapped as coastal types or unclassified
      water instead of Ocean, and about a third of the reference points
      mapped as unclassified water were ocean or other non-wetland.
      Dam-regulated natural lakes, such as Lake Victoria and Lake Baikal,
      are mapped as Reservoir, not Lake.
    * **Mixed and small features:** Because the coastal, inland and
      open-water workflows are combined in that order, vegetated types are
      favoured: salt marsh can be inflated at the coastal&ndash;inland
      transition, and mixed vegetation&ndash;water pixels may be mapped as
      vegetated types such as seasonal floodplain marsh. Small and linear
      types, such as canals and narrow rivers, are captured only in part at
      10 m. Canals include navigation channels.
    * **Change detection:** Differences between periods should not be
      equated with wetland loss, and the periods compared should be chosen
      with care. Only the 2021&ndash;2025 5-year product has been validated,
      and errors in each map can exceed real change, so change estimates need
      their own validation.
    * **Coastal classes:** Coastal classes depend partly on 3-year high- and
      low-tide Sentinel-2 composites, so the 3-year periods are recommended
      for coastal types.
    * **Regional models:** Class boundaries can show discontinuities at the
      edges of processing regions.
    * **Ocean class:** Ocean (class 27) is not a wetland, but is kept because
      it sets the seaward limit of the shoreline and intertidal types. As open
      water, it has high `mean_prob` and `wetland_frequency` values. Wetland
      pixels are those where `mode_class` is unmasked and is not 27.
    * **Probability band:** `mean_prob` is produced for all analysed pixels;
      the mapped wetland extent is defined by the class band, not by a
      probability threshold.
    * **Pyramiding:** `class_frequency` and `wetland_frequency` use mode
      pyramiding: at scales coarser than 10 m, values are the most common
      number of years.
    * **Coverage:** Global, excluding Antarctica, Greenland and 38 other
      territories, mostly small islands.
  |||,
  'gee:categories': ['ecosystems', 'surface-ground-water'],
  keywords: [
    'classification',
    'global',
    'landcover',
    'water',
    'wetland',
  ],
  providers: [
    gww.producer,
    ee.host_provider(self_ee_catalog_url),
  ],
  extent: ee.extent(-180.0, -57.0, 180.0, 84.0,
                    '2017-01-01T00:00:00Z', '2026-01-01T00:00:00Z'),
  summaries: {
    gsd: [10.0],
    'eo:bands': [
      {
        name: 'mode_class',
        description: 'Most frequent wetland ecosystem type over the window. Ties are broken by the highest mean predicted probability.',
        'gee:classes': gww.typology_classes,
      },
      {
        name: 'mean_prob',
        description: 'Mean over the window of the annual combined probability of all wetland classes. Values are high on Ocean (class 27) pixels, and the band is produced for all analysed pixels, not only the mapped wetland extent.',
        'gee:units': units.percent,
      },
      {
        name: 'class_frequency',
        description: 'Number of years in the window in which the pixel was assigned mode_class (class-specific).',
        'gee:units': units.year,
      },
      {
        name: 'wetland_frequency',
        description: 'Number of years in the window in which the pixel was mapped as wetland, regardless of class. Ocean (class 27) pixels are also counted.',
        'gee:units': units.year,
      },
    ],
    mean_prob: {minimum: 0, maximum: 100, 'gee:estimated_range': false},
    class_frequency: {minimum: 1, maximum: 5, 'gee:estimated_range': false},
    wetland_frequency: {minimum: 1, maximum: 5, 'gee:estimated_range': false},
    'gee:visualizations': [
      {
        display_name: 'Dominant wetland type (2023-2025)',
        lookat: {lon: 104.0, lat: 12.95, zoom: 9},
        image_visualization: {
          band_vis: {
            min: [1],
            max: [31],
            palette: gww.typology_palette,

            bands: ['mode_class'],
          },
        },
      },
    ],
    'gee:schema': [
      {
        name: 'period',
        description: 'Aggregation window as startYear-endYear, e.g. 2023-2025',
        type: ee_const.var_type.string,
      },
      {
        name: 'startYear',
        description: 'First year of the aggregation window',
        type: ee_const.var_type.int,
      },
      {
        name: 'endYear',
        description: 'Last year of the aggregation window (inclusive)',
        type: ee_const.var_type.int,
      },
      {
        name: 'centerYear',
        description: 'Center year of the aggregation window',
        type: ee_const.var_type.int,
      },
      {
        name: 'range',
        description: 'Length of the aggregation window in years (3 or 5)',
        type: ee_const.var_type.int,
      },
      {
        name: 'version',
        description: 'Product version',
        type: ee_const.var_type.string,
      },
      {
        name: 'region',
        description: 'Processing region (tiling unit)',
        type: ee_const.var_type.string,
      },
    ],
  },
  'gee:interval': {
    type: 'cadence',
    unit: 'year',
    interval: 3,
    description: 'Non-overlapping 3-year windows and overlapping 5-year windows stepped every 2 years.',
  },
  'sci:citation': gww.citation,
  'sci:publications': [
    {
      citation: |||
        Keith, D. A., Ferrer-Paris, J. R., Nicholson, E., et al. (2022). A
        function-based typology for Earth's ecosystems. Nature, 610(7932),
        513&ndash;518.
        [doi:10.1038/s41586-022-05318-4](https://doi.org/10.1038/s41586-022-05318-4)
      |||,
      doi: '10.1038/s41586-022-05318-4',
    },
    {
      citation: |||
        Brown, C. F., Kazmierski, M. R., Pasquarella, V. J., et al. (2025).
        AlphaEarth Foundations: an embedding field model for accurate and
        efficient global mapping from sparse label data. arXiv preprint
        arXiv:2507.22291.
        [doi:10.48550/arXiv.2507.22291](https://doi.org/10.48550/arXiv.2507.22291)
      |||,
      doi: '10.48550/arXiv.2507.22291',
    },
  ],
  'gee:terms_of_use': |||
    This dataset is licensed under
    [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/) and requires the
    following attribution: "Global Wetland Watch (DHI, UNEP-DHI, UNEP), 2026".

    This dataset was produced using Copernicus WorldDEM-30 data. The
    organisations in charge of the Copernicus programme by law or by
    delegation do not incur any liability for any use of the Copernicus
    WorldDEM-30.
  |||,
  'gee:status': 'beta',
  'gee:type': ee_const.gee_type.image_collection,
  license: license.id,
  links: ee.standardLinks(subdir, id),
  type: ee_const.stac_type.collection,
  stac_version: ee_const.stac_version,
  stac_extensions: [
    ee_const.ext_eo,
    ee_const.ext_sci,
    ee_const.ext_ver,
  ],
}
