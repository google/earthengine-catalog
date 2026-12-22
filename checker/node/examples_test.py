"""Tests for examples."""

import pathlib
from unittest import mock

from checker import stac
from checker import test_utils
from checker.node import examples
from absl.testing import absltest

TABLE = stac.GeeType.TABLE
TABLE_COLLECTION = stac.GeeType.TABLE_COLLECTION

IMAGE_ID = 'A/B'
IMAGE_JS = 'A/A_B.js'
IMAGE_PREVIEW_JS = 'A/A_B_preview.js'

PROJECTS_IMAGE_ID = 'projects/G/H'
PROJECTS_IMAGE_JS = 'G/projects_G_H.js'
PROJECTS_IMAGE_PREVIEW_JS = 'G/projects_G_H_preview.js'

TABLE_ID = 'C/D'
TABLE_JS = 'C/C_D.js'
TABLE_FEATUREVIEW_JS = 'C/C_D_FeatureView.js'
TABLE_PREVIEW_JS = 'C/C_D_preview.js'

TABLE_WITHOUT_FEATUREVIEW_ID = 'A/B'

TABLE_WITHOUT_JS = 'E/F'
TABLE_WITHOUT_JS_FEATUREVIEW_JS = 'E/E_F_FeatureView.js'
TABLE_WITHOUT_JS_PREVIEW_JS = 'E/E_F_preview.js'

PREVIEW_EXCEPTION_ID = 'ACA/reef_habitat/v1_0'
PREVIEW_EXCEPTION_JS = 'ACA/ACA_reef_habitat_v1_0.js'
PREVIEW_EXCEPTION_PREVIEW_JS = 'ACA/ACA_reef_habitat_v1_0_preview.js'

CASE_MISMATCH_ID = 'projects/openet/assets/foo'
# The directory is 'OpenET' on disk, but the ID uses 'openet'
CASE_MISMATCH_JS = 'OpenET/projects_openet_assets_foo.js'
CASE_MISMATCH_PREVIEW_JS = 'OpenET/projects_openet_assets_foo_preview.js'


def mock_load(examples_root: pathlib.Path) -> set[str]:
  return {
      IMAGE_JS,
      PROJECTS_IMAGE_JS,
      TABLE_JS,
      TABLE_FEATUREVIEW_JS,
      TABLE_WITHOUT_JS_FEATUREVIEW_JS,
      PREVIEW_EXCEPTION_JS,
      CASE_MISMATCH_JS.lower(),
  }


def mock_load_previews(examples_root: pathlib.Path) -> set[str]:
  return {
      IMAGE_PREVIEW_JS,
      PROJECTS_IMAGE_PREVIEW_JS,
      TABLE_PREVIEW_JS,
      TABLE_WITHOUT_JS_PREVIEW_JS,
      PREVIEW_EXCEPTION_PREVIEW_JS,
      CASE_MISMATCH_PREVIEW_JS.lower(),
  }


class ValidExamplesTest(test_utils.NodeTest):

  def setUp(self):
    super().setUp()
    self.check = examples.Check  # pyrefly: ignore[bad-assignment]
    self.check.scripts = set()  # pyrefly: ignore[missing-attribute]
    self.enter_context(mock.patch.object(examples, 'load', mock_load))
    self.enter_context(
        mock.patch.object(examples, 'load_previews', mock_load_previews))

  def test_catalog(self):
    self.assert_catalog({})

  def test_exists(self):
    self.assert_collection({}, dataset_id=IMAGE_ID)

  def test_exists_projects(self):
    self.assert_collection({}, dataset_id=PROJECTS_IMAGE_ID)

  def test_exists_ccdc(self):
    # There are scripts for CCDC in the mock output above, yet
    # the test passes.
    self.assert_collection({}, dataset_id='GOOGLE/GLOBAL_CCDC/V1')

  def test_exists_table(self):
    self.assert_collection({}, dataset_id=TABLE_ID, gee_type=TABLE)

  def test_exists_case_mismatch(self):
    self.assert_collection({}, dataset_id=CASE_MISMATCH_ID)

  def test_skip_featureview_generation(self):
    self.assert_collection(
        {'gee:skip_featureview_generation': True},
        dataset_id=TABLE_WITHOUT_FEATUREVIEW_ID,
        gee_type=TABLE)

  def test_missing_scripts_incomplete_exception(self):
    self.assert_collection(
        {'gee:status': 'incomplete'},
        dataset_id=TABLE_WITHOUT_JS,
        gee_type=TABLE,
    )

  def test_table_missing_featureview_beta(self):
    self.assert_collection(
        {'gee:status': 'beta'},
        dataset_id=TABLE_WITHOUT_FEATUREVIEW_ID,
        gee_type=TABLE)

  def test_table_missing_featureview_deprecated(self):
    self.assert_collection(
        {'gee:status': 'deprecated'},
        dataset_id=TABLE_WITHOUT_FEATUREVIEW_ID,
        gee_type=TABLE)

  def test_empty_id_skipped(self):
    self.assert_collection({}, dataset_id='')

  def test_non_string_id_skipped(self):
    # Intentionally pass non-str ids to verify malformed STAC JSON handling.
    self.assert_collection({}, dataset_id=None)  # pyrefly: ignore[bad-argument-type]
    self.assert_collection({}, dataset_id=123)  # pyrefly: ignore[bad-argument-type]


class ErrorExamplesTest(test_utils.NodeTest):

  def setUp(self):
    super().setUp()
    self.check = examples.Check  # pyrefly: ignore[bad-assignment]
    self.check.scripts = set()  # pyrefly: ignore[missing-attribute]
    self.enter_context(mock.patch.object(examples, 'load', mock_load))
    self.enter_context(
        mock.patch.object(examples, 'load_previews', mock_load_previews))

  def test_does_not_exist(self):
    self.assert_collection(
        {},
        ['Missing script: a/a_collection.js',
         'Missing preview script: a/a_collection_preview.js'])

  def test_table_missing_featureview(self):
    self.assert_collection(
        {},
        'Missing FeatureView script: A/A_B_FeatureView.js',
        dataset_id=TABLE_WITHOUT_FEATUREVIEW_ID,
        gee_type=TABLE,
    )

  def test_table_missing_featureview_ready(self):
    self.assert_collection(
        {'gee:status': 'ready'},
        'Missing FeatureView script: A/A_B_FeatureView.js',
        dataset_id=TABLE_WITHOUT_FEATUREVIEW_ID,
        gee_type=TABLE,
    )

  def test_table_missing_table_script(self):
    self.assert_collection(
        {},
        'Missing script: E/E_F.js',
        dataset_id=TABLE_WITHOUT_JS,
        gee_type=TABLE,
    )

  def test_image_cannot_have_featureview(self):
    self.assert_collection(
        {},
        'Only a table can have a FeatureView script: C/C_D_FeatureView.js',
        dataset_id=TABLE_ID,
    )

  def test_remove_preview_script_from_exceptions(self):
    self.assert_collection(
        {},
        'Remove preview script from _PREVIEW_EXCEPTIONS: '
        + PREVIEW_EXCEPTION_PREVIEW_JS,
        dataset_id=PREVIEW_EXCEPTION_ID,
    )


if __name__ == '__main__':
  absltest.main()
