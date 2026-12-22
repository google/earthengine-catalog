// Shared values for the Global Wetland Watch (GWW) datasets.
local ee = import 'earthengine.libsonnet';

{
  subdir: 'global-wetland-watch',

  // Global Wetland Watch is the producer and licensor. The partners (DHI,
  // UNEP-DHI and UNEP) are named in the catalog description.
  producer: ee.producer_provider(
    'Global Wetland Watch', 'https://www.globalwetlandwatch.org/'),

  // Wetland typology classes, with their reporting category and corresponding
  // IUCN Global Ecosystem Typology (GET) functional groups where applicable.
  // Used by the class bands of results/annual/v1 and results/multiannual/v1.
  typology_classes: [
    {value: 1, color: 'f2d27c', description: 'Sandy shoreline (Coastal; GET MT1.3 Sandy shorelines)'},
    {value: 2, color: 'c06b3e', description: 'Muddy shoreline (Coastal; GET MT1.2 Muddy shorelines)'},
    {value: 3, color: '6f6f6f', description: 'Rocky shoreline (Coastal; GET MT1.1 Rocky shorelines)'},
    {value: 4, color: 'e6d8a8', description: 'Salt marsh (Coastal; GET MFT1.3 Coastal saltmarshes and reedbeds)'},
    {value: 5, color: '7fa65a', description: 'Intertidal forest and shrub (Coastal; GET MFT1.2 Intertidal forests and shrublands)'},
    {value: 10, color: '1f5f3a', description: 'Permanent marsh (Inland palustrine; GET TF1.3 Permanent marshes)'},
    {value: 11, color: 'b5cf4a', description: 'Seasonal floodplain marsh (Inland palustrine; GET TF1.4 Seasonal floodplain marshes)'},
    {value: 12, color: '4e7a55', description: 'Forested wetland (Inland palustrine; GET TF1.1 Tropical flooded forests and peat forests; TF1.2 Subtropical/temperate forested wetlands; includes boreal forested wetlands and treed peatlands)'},
    {value: 13, color: 'f1a6a6', description: 'Aquafarm (Artificial; GET M4.2 Marine aquafarms; F3.4 Freshwater aquafarms)'},
    {value: 14, color: '7a5b2e', description: 'Bog (Inland palustrine; GET TF1.6 Boreal, temperate and montane peat bogs; not restricted to boreal, temperate and montane regions)'},
    {value: 15, color: 'b89a5a', description: 'Fen (Inland palustrine; GET TF1.7 Boreal and temperate fens; not restricted to boreal and temperate regions, also includes other groundwater-dependent wetlands)'},
    {value: 16, color: 'f0d35c', description: 'Aquatic and semi-aquatic cropland (Artificial; GET F3.3 Rice paddies; includes rice paddies and other aquatic and semi-aquatic crops)'},
    {value: 21, color: '3fa9a6', description: 'Reservoir (Artificial; GET F3.1 Large reservoirs)'},
    {value: 22, color: '7fe3e6', description: 'Canal, ditch and drain (Artificial; GET F3.5 Canals, ditches and drains)'},
    {value: 23, color: '8f63a8', description: 'Salt and soda lake (Inland open water; GET F2.6 Permanent salt and soda lakes; F2.7 Ephemeral salt lakes)'},
    {value: 24, color: 'e8ddf0', description: 'Saltpan (Inland open water; within GET F2.7 Ephemeral salt lakes; not separated in the GET)'},
    {value: 25, color: '5fa8d3', description: 'Lake (Inland open water; GET F2 Lakes)'},
    {value: 26, color: '4f66b2', description: 'Estuary and bay (Coastal; GET FM1.2 Permanently open riverine estuaries and bays)'},
    {value: 27, color: '1f3f7a', description: 'Ocean (not a wetland; exclude it when computing wetland extent)'},
    {value: 28, color: '6a8fd9', description: 'River and stream (Inland open water; GET F1 Rivers and streams)'},
    {value: 29, color: 'c7dbf2', description: 'Floodplain (Inland palustrine; GET TF1.5 Episodic arid floodplains; not restricted to arid environments)'},
    {value: 30, color: '3b86b3', description: 'Lagoon (Coastal; GET FM1.3 Intermittently closed and open lakes and lagoons; also includes semi-enclosed lagoons open to the sea)'},
    {value: 31, color: 'bdbdbd', description: 'Unclassified water (Inland open water; open water with no existing data to assign a type; counts as wetland but is not one of the 21 types; to be addressed in a future version)'},
  ],

  // Palette for visualizing the class bands with min 1 and max 31: entry i is
  // the color of class value i + 1. Unused values (6-9, 17-20) are white.
  typology_palette: [
    'f2d27c', 'c06b3e', '6f6f6f', 'e6d8a8', '7fa65a',  // 1-5
    'ffffff', 'ffffff', 'ffffff', 'ffffff',            // 6-9 (unused)
    '1f5f3a', 'b5cf4a', '4e7a55', 'f1a6a6', '7a5b2e',  // 10-14
    'b89a5a', 'f0d35c',                                // 15-16
    'ffffff', 'ffffff', 'ffffff', 'ffffff',            // 17-20 (unused)
    '3fa9a6', '7fe3e6', '8f63a8', 'e8ddf0', '5fa8d3',  // 21-25
    '4f66b2', '1f3f7a', '6a8fd9', 'c7dbf2', '3b86b3',  // 26-30
    'bdbdbd',                                          // 31
  ],

  // Pre-print describing the GWW products (all entries except PALSAR-2 CCDC).
  citation: |||
    Druce, D., Zhang, P., Kruger, G., Crane, S., Emslie-Smith, M., Heichen, A.,
    Rai, A., O'Neil Fisher, M., Bondo, T. and Tøttrup, C. (2026). A global 10 m
    map of wetland types to support implementation of the Convention on
    Wetlands, the Sustainable Development Goals and the Global Biodiversity
    Framework. Preprint, Zenodo.
    [doi:10.5281/zenodo.24711986](https://doi.org/10.5281/zenodo.24711986)
  |||,

  // Non-liability notice from Article 6(c) of the Copernicus WorldDEM-30
  // licence. Used by entries that carry the Copernicus WorldDEM-30 credit
  // notice (results/annual/v1, results/multiannual/v1, features/hand/v1).
  copernicus_worlddem_disclaimer: |||
    This dataset was produced using Copernicus WorldDEM-30 data. The
    organisations in charge of the Copernicus programme by law or by
    delegation do not incur any liability for any use of the Copernicus
    WorldDEM-30.
  |||,

  // Shared terms of use for results/annual/v1 and results/multiannual/v1.
  typology_terms_of_use: |||
    This dataset is licensed under
    [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/) and requires the
    following attribution: "Global Wetland Watch (DHI, UNEP-DHI, UNEP), 2026".
  ||| + '\n' + self.copernicus_worlddem_disclaimer,

  // Shared methods summary for results/annual/v1 and results/multiannual/v1.
  typology_methods(subject): |||
    %(subject)s are produced with regionally trained random-forest classifiers
    whose main input is the AlphaEarth Foundations annual satellite
    embeddings, complemented by tidal composites on coasts and by existing
    thematic datasets for open water. Three workflows, for coastal wetlands,
    inland wetlands and open water, each classify part of the map, and their
    outputs are combined in that order of precedence. Full methods are
    described in
    [Druce et al. (2026)](https://doi.org/10.5281/zenodo.24711986).
  ||| % {subject: subject},

  // Shared third-party datasets attribution paragraph for the typology entries.
  typology_third_party_datasets: |||
    This dataset was produced using these third-party datasets: the
    AlphaEarth Foundations Satellite Embedding dataset ("The AlphaEarth
    Foundations Satellite Embedding
    [dataset](https://developers.google.com/earth-engine/datasets/catalog/GOOGLE_SATELLITE_EMBEDDING_V1_ANNUAL)
    is produced by Google and Google DeepMind."); modified Copernicus Sentinel
    data (2017–2025); the Copernicus DEM GLO-30 water body mask
    (produced using Copernicus WorldDEM-30 © DLR e.V. 2010-2014 and © Airbus
    Defence and Space GmbH 2014-2018 provided under COPERNICUS by the European
    Union and ESA; all rights reserved); CORINE Land Cover 2018 (contains
    modified Copernicus Land Monitoring Service information); OSM Water
    Layer v2.0 (data © OpenStreetMap contributors); and FABDEM V1-2,
    which underlies the Global Wetland Watch
    [Height Above Nearest Drainage (HAND)](https://developers.google.com/earth-engine/datasets/catalog/projects_global-wetland-watch_assets_features_hand_v1)
    layer used in the classification rules (FABDEM V1-2 © Fathom, used
    with permission). Seed regions for
    open-water types were also adapted from the SWOT River Database (SWORD)
    v16 ([Altenau et al., 2023](https://doi.org/10.5281/zenodo.10013982)),
    GLAKES ([Pi et al., 2022](https://doi.org/10.5281/zenodo.7016548)), the
    Global Dam Watch database v1.0
    ([Lehner et al., 2024](https://doi.org/10.6084/m9.figshare.25988293.v1)),
    a global dataset of intermittently closed and open lakes and lagoons
    ([McSweeney et al., 2017](https://doi.org/10.1016/j.geomorph.2017.04.022);
    data from [Khojasteh, 2025](https://doi.org/10.5281/zenodo.15525709)),
    the Tropical Pond Aquaculture and Coastal Wetlands dataset
    ([Eastman et al., 2020](https://www.arcgis.com/home/item.html?id=c8920d5ccd9e4e2f91f7a537b2120a3a);
    source: © 2014-2022 Clark Labs, accessed through Global Forest Watch)
    and a global dataset of aquaculture ponds
    ([Wang et al., 2024](https://doi.org/10.5281/zenodo.5643036);
    [Wang et al., 2022](https://doi.org/10.1016/j.jag.2022.103100);
    [Zhang et al., 2023](https://doi.org/10.1016/j.jag.2023.103518)).
    The full list of datasets used for training labels and seed regions is
    given in Supplementary Table S1 of Druce et al. (2026).
  |||,

  // Shared Possible Uses bullet for results/annual/v1 and results/multiannual/v1.
  typology_mea_possible_use: |||
    * **Reporting under multilateral environmental agreements:** As an initial
      spatial baseline for national wetland inventories and reporting under
      the Ramsar Convention, the Convention on Biological Diversity and
      Sustainable Development Goal 6; formal national reporting requires
      national validation and review.
  |||,

  // Shared Limitations bullets for results/annual/v1 and results/multiannual/v1.
  typology_shared_limitations(accuracy_product, accuracy_categories_note): |||
    * **Accuracy:** Accuracy was assessed only for the 2021–2025
      %(accuracy_product)s, with a global reference sample. The results
      support global reporting of wetland extent and of the four reporting
      categories%(accuracy_categories_note)s. Mapped global wetland area
      (13.39 million km²) is below the sample-based estimate
      (14.80 ± 1.77 million km²), with about 2 million km²
      of wetland estimated as omitted (the least precise part of the
      assessment, resting on 5 of 302 non-wetland reference points).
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
    * **Known errors:** Some open sea (about 0.06 million km² in the
      2021–2025 product) is mapped as coastal types or unclassified
      water instead of Ocean, and about a third of the reference points
      mapped as unclassified water were ocean or other non-wetland.
      Dam-regulated natural lakes, such as Lake Victoria and Lake Baikal,
      are mapped as Reservoir, not Lake.
    * **Mixed and small features:** Because the coastal, inland and
      open-water workflows are combined in that order, vegetated types are
      favoured: salt marsh can be inflated at the coastal–inland
      transition, and mixed vegetation–water pixels may be mapped as
      vegetated types such as seasonal floodplain marsh. Small and linear
      types, such as canals and narrow rivers, are captured only in part at
      10 m. Canals include navigation channels.
  ||| % {
    accuracy_product: accuracy_product,
    accuracy_categories_note: accuracy_categories_note,
  },
}
