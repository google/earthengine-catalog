// Shared description footer for active OpenET monthly collections so
// aggregation caveats, ensemble-band notes, and the methods link live in one
// place alongside each version's own caveats.
local v2_1_intro = '\n' + importstr '../collection_v2_1.md';
local v2_0_pre2000_intro = importstr '../collection_v2_0_pre2000.md';
local v2_0_intro = |||

  Note: Monthly pixels can be masked during cloudy or snowy periods, especially
  in winter and across multi-year windows.
|||;

local aggregation_note = |||
  When aggregating across months, check monthly coverage and fill missing
  months—or restrict to the growing season—rather than summing across masked
  months (which treats them as zero) or dropping incomplete pixels or regions
  (which can bias samples toward sunnier, lower-elevation locations). Monthly
  images are tiled in the Military Grid Reference System (MGRS), so mosaic each
  month before summing to avoid double-counting narrow overlaps along Universal
  Transverse Mercator (UTM) zone seams.
|||;

local ensemble_note = |||
  Individual models can drop out in different months, so check
  `et_ensemble_mad_count` and `et_ensemble_mad_index` when comparing across
  seasons or regions.
|||;

local methods_link = |||
  [Additional information](https://etdata.org/methods/)
|||;

local version = {
  v2_0: 'v2_0',
  v2_0_pre2000: 'v2_0_pre2000',
  v2_1: 'v2_1',
};

local intros = {
  [version.v2_0]: v2_0_intro,
  [version.v2_0_pre2000]: v2_0_pre2000_intro,
  [version.v2_1]: v2_1_intro,
};

{
  version: version,

  // Returns the Markdown footer appended to an OpenET collection description.
  // `collection_version` must be a `version.*` constant (`v2_0`,
  // `v2_0_pre2000`, or `v2_1`). Set `is_ensemble` to true on ensemble
  // collections to include model-count guidance.
  footer(collection_version, is_ensemble=false):
    intros[collection_version]
    + '\n' + aggregation_note
    + (if is_ensemble then '\n' + ensemble_note else '')
    + '\n' + methods_link,
}
