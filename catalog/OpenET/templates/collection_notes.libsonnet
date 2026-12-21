// Shared description footer for active OpenET monthly collections so
// version-specific notes and the methods link are assembled in one place.
local v2_1_intro = importstr '../collection_v2_1.md';
local v2_0_pre2000_intro = importstr '../collection_v2_0_pre2000.md';
local methods_link = '[Additional information](https://etdata.org/methods/)';

local version = {
  v2_0: 'v2_0',
  v2_0_pre2000: 'v2_0_pre2000',
  v2_1: 'v2_1',
};

local intros = {
  [version.v2_0]: '',
  [version.v2_0_pre2000]: v2_0_pre2000_intro,
  [version.v2_1]: v2_1_intro,
};

{
  version: version,

  // Returns the Markdown footer appended to an OpenET collection description.
  // `collection_version` must be a `version.*` constant (`v2_0`,
  // `v2_0_pre2000`, or `v2_1`).
  footer(collection_version):
    intros[collection_version]
    + '\n' + methods_link
    + (if collection_version == version.v2_0 then '\n' else ''),
}
