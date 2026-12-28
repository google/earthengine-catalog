local id = 'FEMA/NRI/CENSUS_TRACTS/V1_20';
local subdir = 'FEMA';

local ee_const = import 'earthengine_const.libsonnet';
local ee = import 'earthengine.libsonnet';
local spdx = import 'spdx.libsonnet';
local nri_schema = import 'FEMA_NRI_schema.libsonnet';

local license = spdx.proprietary;

local basename = std.strReplace(id, '/', '_');
local self_ee_catalog_url = ee_const.ee_catalog_url + basename;

{
  stac_version: ee_const.stac_version,
  type: ee_const.stac_type.collection,
  stac_extensions: [
    ee_const.ext_sci,
    ee_const.ext_ver,
  ],
  id: id,
  title: 'FEMA National Risk Index (NRI) Census Tracts v1.20',
  version: '1.20.0',
  'gee:type': ee_const.gee_type.table,
  description: |||
    The Federal Emergency Management Agency (FEMA)
    [National Risk Index (NRI)](https://www.fema.gov/flood-maps/products-tools/national-risk-index)
    v1.20.0 (December 2025) quantifies relative natural hazard risk across
    85,154 U.S. Census Tracts spanning all 50 states, the District of Columbia,
    and five U.S. territories (American Samoa, Guam, the Northern Mariana
    Islands, Puerto Rico, and the U.S. Virgin Islands).

    Risk is modeled as the product of Expected Annual Loss (EAL) and a
    Community Risk Factor (CRF) that scales losses by Social Vulnerability
    (derived from the U.S. Census Bureau's Community Resilience Estimates Social
    Vulnerability Measure (CRE-SVM)) and Community Resilience (derived from a
    FEMA-modified version of the University of South Carolina Hazards
    Vulnerability & Resilience Institute's (HVRI) Baseline Resilience Indicators
    for Communities (BRIC)). For each Census
    Tract, this table provides composite risk metrics alongside exposure,
    historic loss ratio, expected annual loss, loss rate, risk score, and
    qualitative risk rating columns across all 18 natural hazards:

    * **AVLN**: Avalanche
    * **CFLD**: Coastal Flooding
    * **CWAV**: Cold Wave
    * **DRGT**: Drought
    * **ERQK**: Earthquake
    * **HAIL**: Hail
    * **HRCN**: Hurricane
    * **HWAV**: Heat Wave
    * **IFLD**: Inland Flooding
    * **ISTM**: Ice Storm
    * **LNDS**: Landslide
    * **LTNG**: Lightning
    * **SWND**: Strong Wind
    * **TRND**: Tornado
    * **TSUN**: Tsunami
    * **VLCN**: Volcanic Activity
    * **WFIR**: Wildfire
    * **WNTW**: Winter Weather

    **Key Notes and Limitations:**

    * **Boundaries:** Census Tract geometries follow 2021 U.S. Census
      TIGER/Line boundaries nationwide, except Connecticut, which uses 2024
      TIGER/Line boundaries reflecting its nine planning regions.
    * **U.S. Territories:** The 1,061 tracts in American Samoa, Guam, the
      Northern Mariana Islands, Puerto Rico, and the U.S. Virgin Islands report
      `Insufficient Data` (with omitted numeric properties) for Community
      Resilience, Wildfire, and several other hazards.
    * **Probabilistic Hazard Models:** Event-count fields (`CFLD_EVNTS`,
      `ERQK_EVNTS`, and `WFIR_EVNTS`) are unpopulated in v1.20.0 because
      Coastal Flooding, Earthquake, and Wildfire use probabilistic models
      rather than historical event counts.
    * **Intended Use:** National Risk Index scores represent relative national
      percentiles (0-100) intended for community-level planning and screening,
      not site-specific engineering or insurance underwriting.

    For methodology and full field definitions, see the
    [OpenFEMA National Risk Index data page](https://www.fema.gov/about/openfema/data-sets/national-risk-index-data)
    and the
    [National Risk Index Technical Documentation](https://www.fema.gov/sites/default/files/documents/fema_national-risk-index_technical-documentation.pdf).
  |||,
  license: license.id,
  links: ee.standardLinks(subdir, id) + [
    ee.link.example(id, subdir, basename + '_FeatureView'),
    {
      rel: ee_const.rel.source,
      href: 'https://www.fema.gov/about/openfema/data-sets/national-risk-index-data',
    },
  ],
  'gee:categories': [
    'fire',
    'infrastructure-boundaries',
    'population',
    'weather-and-climate',
  ],
  keywords: [
    'census',
    'flood',
    'us',
    'wildfire',
  ],
  providers: [
    ee.producer_provider(
      'Federal Emergency Management Agency (FEMA)',
      'https://www.fema.gov/flood-maps/products-tools/national-risk-index',
    ),
    ee.host_provider(self_ee_catalog_url),
  ],
  extent: ee.extent(
    -180.0,
    -14.6,
    180.0,
    71.5,
    '2025-12-01T00:00:00Z',
    '2026-01-01T00:00:00Z',
  ),
  summaries: {
    'gee:schema': nri_schema.schema,
    'gee:visualizations': [
      {
        display_name: 'Composite National Risk Index Score',
        lookat: {
          lat: 36.5,
          lon: -77.5,
          zoom: 6,
        },
        polygon_visualization: {
          property_name: 'RISK_SCORE',
          property_vis: {
            min: [0.0],
            max: [100.0],
            palette: [
              '4d6dbd',
              '509bc7',
              'f0d55d',
              'e07069',
              'c7445d',
            ],
          },
        },
      },
      {
        display_name: 'Wildfire Risk Index Score',
        lookat: {
          lat: 38.0,
          lon: -121.0,
          zoom: 6,
        },
        polygon_visualization: {
          property_name: 'WFIR_RISKS',
          property_vis: {
            min: [0.0],
            max: [100.0],
            palette: [
              '4d6dbd',
              '509bc7',
              'f0d55d',
              'e07069',
              'c7445d',
            ],
          },
        },
      },
      {
        display_name: 'Composite National Risk Index Score',
        visualize_as: 'FeatureView',
        lookat: {
          lat: 36.5,
          lon: -77.5,
          zoom: 6,
        },
      },
    ],
    'gee:feature_view_ingestion_params': {
      max_features_per_tile: 16000,
      thinning_strategy: 'HIGHER_DENSITY',
      thinning_ranking: ['RISK_SCORE DESC'],
      z_order_ranking: ['RISK_SCORE DESC'],
      prerender_tiles: true,
    },
  },
  'sci:citation': |||
    Federal Emergency Management Agency. (2025). FEMA National Risk Index Data
    v. 1.20.0 [Dataset]. Department of Homeland Security.
    https://www.fema.gov/flood-maps/products-tools/national-risk-index
  |||,
  'gee:terms_of_use': |||
    FEMA National Risk Index data are provided for planning purposes only and
    may be used for commercial purposes; FEMA does not place end-use controls
    on downloaded datasets. However, use of this dataset is subject to the
    [FEMA National Risk Index Terms and Conditions](https://fema.maps.arcgis.com/home/item.html?id=9da4eeb936544335a6db0cd7a8448a51)
    and the
    [OpenFEMA Terms and Conditions](https://www.fema.gov/about/openfema/terms-conditions),
    which include non-standard restrictions and obligations:

    * **No Reverse Engineering:** Users agree not to reverse engineer,
      decompile, or attempt to access or derive underlying proprietary or
      third-party datasets, structures, or information (such as the Spatial
      Hazard Events and Losses Database for the United States (SHELDUS) and
      HVRI BRIC) from the National Risk Index datasets.
    * **Revocation and Destruction on Request:** FEMA may rescind permission to
      use the data if FEMA believes such use does not serve the public
      interest; users agree to cease using the data and destroy any copies if
      requested by FEMA.
    * **Indemnification:** Non-federal entities agree to indemnify and hold
      harmless FEMA, its contractors, employees, and agents against claims and
      expenses arising out of use of the datasets or violation of the terms.
    * **No Agency Seals or Logos:** Users may not use Department of Homeland
      Security (DHS) or FEMA seals or logos without permission.
    * **Mandatory Attribution and Non-Endorsement Disclaimer:** Products using
      these data must include the following statement: *"This product uses the
      Federal Emergency Management Agency's National Risk Index dataset API or
      downloadable datasets but is not endorsed by FEMA. The Federal Government
      or FEMA cannot vouch for the data or analyses derived from these data
      after the data have been retrieved from the Agency's website(s)."*
  |||,
  'gee:unusual_terms_of_use': true,
}
