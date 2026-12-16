local id = 'projects/global-wetland-watch/assets/features/hand/v1';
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

local hand_band(threshold, label, scale) = {
  name: 'hand_' + threshold,
  description: 'Height above nearest drainage relative to ' + scale + ': the drainage network is all cells with at least ' + label + ' upstream cells. Scaled by 10.',
  'gee:units': units.meter,
  'gee:scale': 0.1,
};

{
  id: id,
  title: 'Global Wetland Watch Height Above Nearest Drainage (HAND) v' + version,
  version: version,
  description: |||
    The Height Above Nearest Drainage (HAND) layer gives the vertical
    distance, in meters, between each pixel and the drainage channel it flows
    into ([Nobre et al., 2011](https://doi.org/10.1016/j.jhydrol.2011.03.051)),
    at 1 arc-second (about 30 m) resolution. Low HAND values indicate terrain
    close in height to the drainage network, which is therefore more likely
    to be wet or flooded.

    HAND is derived from FABDEM V1-2 (Forest And Buildings removed Copernicus DEM;
    [Neal and Hawker, 2023](https://doi.org/10.5523/bris.s5hqmjcdj8yo2ibzi9b4ew3sn);
    [Hawker et al., 2022](https://doi.org/10.1088/1748-9326/ac4d4f)),
    a version of the Copernicus GLO-30 digital elevation model (DEM)
    ([European Space Agency, 2022](https://doi.org/10.5270/ESA-c5d3d65)) with
    forests and buildings removed. FABDEM is used with the permission of
    Fathom, the rights holder, which allows this derived product to be
    distributed under CC BY 4.0. Where FABDEM is not available, the
    Copernicus GLO-30 DEM is used directly north of 80°N and around the
    antimeridian between 55°N and 75°N (produced using Copernicus
    WorldDEM-30 © DLR e.V. 2010-2014 and © Airbus Defence and Space GmbH
    2014-2018 provided under COPERNICUS by the European Union and ESA; all
    rights reserved), and the SRTM DEM (1 arc-second) is used in Armenia and
    Azerbaijan, where GLO-30 is not publicly available.

    Each image has three bands, one per drainage network: `hand_100` (small
    streams), `hand_1000` (medium rivers) and `hand_100000` (major rivers),
    where each network consists of all cells with at least 100, 1,000 or
    100,000 upstream cells respectively. Smaller thresholds measure height
    above small streams and capture fine-scale drainage features; larger
    thresholds measure height above major rivers only, giving a broader view
    of the landscape. Values are stored as integers scaled by 10: multiply by
    0.1 to obtain meters.

    **Possible Uses:**

    * **Wetland and floodplain mapping:** As a predictor of where water
      accumulates, for wetland classification and floodplain delineation.
    * **Hydrological screening:** Identifying low-lying areas connected to
      rivers, for flood exposure and restoration planning.
    * **Scale-dependent analysis:** Comparing drainage networks to separate
      areas near small streams from those connected to large rivers.

    **Limitations:**

    * **Relative indicator:** HAND describes position relative to the
      drainage network. It is not a measure of inundation depth or flood
      frequency, and low values do not mean an area is wet (e.g. in arid
      regions or on highly permeable soils).
    * **DEM quality:** HAND inherits errors from the input DEM, including
      residual vegetation and building artifacts (more pronounced where
      GLO-30 or SRTM is used without FABDEM corrections), and is less accurate in very
      flat terrain, where small elevation errors change drainage paths.
    * **Coverage:** Global, excluding Antarctica.
  |||,
  'gee:categories': ['elevation-topography', 'surface-ground-water'],
  keywords: [
    'dem',
    'drainage',
    'elevation',
    'hydrology',
    'topography',
  ],
  providers: [
    gww.producer,
    ee.host_provider(self_ee_catalog_url),
  ],
  // Static layer: the temporal extent is the acquisition period of the
  // underlying Copernicus GLO-30 DEM (via FABDEM), matching the catalog entry
  // for COPERNICUS/DEM/GLO30.
  extent: ee.extent(-180.0, -65.0, 180.0, 85.0,
                    '2010-12-01T00:00:00Z', '2015-01-31T00:00:00Z'),
  summaries: {
    gsd: [30.0],
    'eo:bands': [
      hand_band('100', '100', 'small streams'),
      hand_band('1000', '1,000', 'medium rivers'),
      hand_band('100000', '100,000', 'major rivers'),
    ],
    'gee:visualizations': [
      {
        display_name: 'HAND, 1,000-cell drainage threshold (m x 10)',
        lookat: {lon: 29.95, lat: -1.25, zoom: 11},
        image_visualization: {
          band_vis: {
            min: [0],
            max: [500],
            palette: ['260d40', '3e2e5e', '544d7b', '71618c', '93658f', 'bd6992',
                      'd586aa', 'dfabc9', 'e9cee4', 'f0eafa'],
            bands: ['hand_1000'],
          },
        },
      },
    ],
    'gee:schema': [
      {
        name: 'tile',
        description: '10-degree grid tile, named by its north-west corner, e.g. N55E000',
        type: ee_const.var_type.string,
      },
      {
        name: 'dem',
        description: 'Source DEM(s) of the basins in the tile: FABDEM, COP30 (Copernicus GLO-30), SRTM, or a combination, e.g. COP30,FABDEM',
        type: ee_const.var_type.string,
      },
      {
        name: 'version',
        description: 'Product version',
        type: ee_const.var_type.string,
      },
    ],
  },
  'sci:citation': gww.citation,
  'sci:publications': [
    {
      citation: |||
        Hawker, L., Uhe, P., Paulo, L., Sosa, J., Savage, J., Sampson, C. and
        Neal, J. (2022). A 30 m global map of elevation with forests and
        buildings removed. Environmental Research Letters, 17, 024016.
        [doi:10.1088/1748-9326/ac4d4f](https://doi.org/10.1088/1748-9326/ac4d4f)
      |||,
      doi: '10.1088/1748-9326/ac4d4f',
    },
    {
      citation: |||
        Nobre, A. D., Cuartas, L. A., Hodnett, M., et al. (2011). Height Above
        the Nearest Drainage – a hydrologically relevant new terrain
        model. Journal of Hydrology, 404(1–2), 13–29.
        [doi:10.1016/j.jhydrol.2011.03.051](https://doi.org/10.1016/j.jhydrol.2011.03.051)
      |||,
    },
  ],
  'gee:terms_of_use': |||
    This dataset is licensed under
    [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) and requires the
    following attribution: "Global Wetland Watch (DHI, UNEP-DHI, UNEP), 2026".

    It is derived from FABDEM V1-2
    ([Neal and Hawker, 2023](https://doi.org/10.5523/bris.s5hqmjcdj8yo2ibzi9b4ew3sn),
    University of Bristol;
    [Hawker et al., 2022](https://doi.org/10.1088/1748-9326/ac4d4f)), used with
    the permission of Fathom, the rights holder, which allows this derived
    product to be distributed under CC BY 4.0. Please also credit the
    underlying data when using or distributing this dataset:

    * FABDEM V1-2 © Fathom, used with permission.
    * Produced using Copernicus WorldDEM-30 © DLR e.V. 2010-2014 and
      © Airbus Defence and Space GmbH 2014-2018 provided under COPERNICUS
      by the European Union and ESA; all rights reserved.
  ||| + '\n' + gww.copernicus_worlddem_disclaimer,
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
