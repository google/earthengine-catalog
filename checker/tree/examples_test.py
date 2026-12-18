"""Tests for tree-level unused example and preview scripts check."""

import pathlib
from typing import Any, Optional
from unittest import mock

from absl.testing import absltest
from checker import stac
from checker.tree import examples

Check = examples.Check

CATALOG = stac.StacType.CATALOG
COLLECTION = stac.StacType.COLLECTION
IMAGE = stac.GeeType.IMAGE
TABLE = stac.GeeType.TABLE
NONE = stac.GeeType.NONE

FILE_PATH = pathlib.Path('test/path/should/be/ignored')
UNKNOWN_NODE = stac.Node(
    stac.UNKNOWN_ID, stac.UNKNOWN_PATH, COLLECTION, NONE, {}
)


def collection_node(
    dataset_id: Any,
    gee_type: stac.GeeType = IMAGE,
    stac_data: Optional[dict[str, object]] = None,
) -> stac.Node:
  return stac.Node(dataset_id, FILE_PATH, COLLECTION, gee_type, stac_data or {})


def write_script(root: pathlib.Path, rel_path: str) -> None:
  script_path = root / rel_path
  script_path.parent.mkdir(parents=True, exist_ok=True)
  script_path.write_text('// example\n')


class ExamplesTreeTest(absltest.TestCase):

  def setUp(self):
    super().setUp()
    self.examples_dir = pathlib.Path(self.create_tempdir().full_path)
    self.previews_dir = pathlib.Path(self.create_tempdir().full_path)
    self.mock_examples_root = self.enter_context(
        mock.patch.object(
            stac, 'examples_root', return_value=self.examples_dir, autospec=True
        )
    )
    self.mock_previews_root = self.enter_context(
        mock.patch.object(
            stac, 'previews_root', return_value=self.previews_dir, autospec=True
        )
    )

  def test_valid_separate_roots(self):
    write_script(self.examples_dir, 'A/A_B.js')
    write_script(self.previews_dir, 'A/A_B_preview.js')
    write_script(self.examples_dir, 'C/C_D.js')
    write_script(self.examples_dir, 'C/C_D_FeatureView.js')
    write_script(self.previews_dir, 'C/C_D_preview.js')
    write_script(self.examples_dir, 'G/projects_G_H.js')
    write_script(self.previews_dir, 'G/projects_G_H_preview.js')
    write_script(self.examples_dir, 'FIRMS/FIRMS.js')

    nodes = [
        stac.Node('A', FILE_PATH, CATALOG, NONE, {}),
        collection_node('A/B'),
        collection_node('C/D', gee_type=TABLE),
        collection_node('projects/G/H'),
        collection_node('FIRMS'),
    ]
    issues = list(Check.run(nodes))
    self.assertEqual(0, len(issues))

  def test_valid_shared_examples_and_previews_root(self):
    # Matches the external GitHub layout where examples/ holds both scripts.
    shared_dir = pathlib.Path(self.create_tempdir().full_path)
    write_script(shared_dir, 'A/A_B.js')
    write_script(shared_dir, 'A/A_B_preview.js')
    self.mock_examples_root.return_value = shared_dir
    self.mock_previews_root.return_value = shared_dir

    issues = list(Check.run([collection_node('A/B')]))
    self.assertEqual(0, len(issues))

  def test_unused_scripts_in_shared_root(self):
    shared_dir = pathlib.Path(self.create_tempdir().full_path)
    write_script(shared_dir, 'A/A_B.js')
    write_script(shared_dir, 'A/A_ORPHAN.js')
    write_script(shared_dir, 'A/A_ORPHAN_preview.js')
    self.mock_examples_root.return_value = shared_dir
    self.mock_previews_root.return_value = shared_dir

    issues = list(Check.run([collection_node('A/B')]))
    expect = [
        Check.new_issue(UNKNOWN_NODE, 'Unused example script: A/A_ORPHAN.js'),
        Check.new_issue(
            UNKNOWN_NODE, 'Unused preview script: A/A_ORPHAN_preview.js'
        ),
    ]
    self.assertEqual(expect, issues)

  def test_valid_openet_case_mismatch(self):
    write_script(self.examples_dir, 'OpenET/projects_openet_assets_foo.js')
    write_script(
        self.previews_dir, 'OpenET/projects_openet_assets_foo_preview.js'
    )
    issues = list(Check.run([collection_node('projects/openet/assets/foo')]))
    self.assertEqual(0, len(issues))

  def test_non_openet_case_mismatch_rejected(self):
    write_script(self.examples_dir, 'a/a_b.js')
    write_script(self.examples_dir, 'USGS/USGS_openet_foo.js')

    issues = list(
        Check.run([collection_node('A/B'), collection_node('USGS/OPENET/foo')])
    )
    expect = [
        Check.new_issue(
            UNKNOWN_NODE, 'Unused example script: USGS/USGS_openet_foo.js'
        ),
        Check.new_issue(UNKNOWN_NODE, 'Unused example script: a/a_b.js'),
    ]
    self.assertEqual(expect, issues)

  def test_case_colliding_scripts_flagged(self):
    write_script(self.examples_dir, 'OpenET/projects_openet_assets_foo.js')
    write_script(self.examples_dir, 'openet/projects_openet_assets_foo.js')

    issues = list(Check.run([collection_node('projects/openet/assets/foo')]))
    expect = [
        Check.new_issue(
            UNKNOWN_NODE,
            'Duplicate example script differing only by case: '
            'OpenET/projects_openet_assets_foo.js and '
            'openet/projects_openet_assets_foo.js',
        )
    ]
    self.assertEqual(expect, issues)

  def test_case_colliding_non_openet_scripts_flagged(self):
    write_script(self.examples_dir, 'A/A_B.js')
    write_script(self.examples_dir, 'A/A_b.js')

    issues = list(Check.run([collection_node('A/B'), collection_node('A/b')]))
    expect = [
        Check.new_issue(
            UNKNOWN_NODE,
            'Duplicate example script differing only by case: '
            'A/A_B.js and A/A_b.js',
        ),
    ]
    self.assertEqual(expect, issues)

  def test_case_colliding_unused_non_openet_scripts_flagged(self):
    write_script(self.examples_dir, 'A/FOO.js')
    write_script(self.examples_dir, 'A/foo.js')

    issues = list(Check.run([]))
    expect = [
        Check.new_issue(UNKNOWN_NODE, 'Unused example script: A/FOO.js'),
        Check.new_issue(
            UNKNOWN_NODE,
            'Duplicate example script differing only by case: '
            'A/FOO.js and A/foo.js',
        ),
        Check.new_issue(UNKNOWN_NODE, 'Unused example script: A/foo.js'),
    ]
    self.assertEqual(expect, issues)

  def test_case_colliding_unused_scripts_both_reported(self):
    write_script(self.examples_dir, 'OpenET/FOO.js')
    write_script(self.examples_dir, 'OpenET/foo.js')

    issues = list(Check.run([]))
    expect = [
        Check.new_issue(UNKNOWN_NODE, 'Unused example script: OpenET/FOO.js'),
        Check.new_issue(
            UNKNOWN_NODE,
            'Duplicate example script differing only by case: '
            'OpenET/FOO.js and OpenET/foo.js',
        ),
        Check.new_issue(UNKNOWN_NODE, 'Unused example script: OpenET/foo.js'),
    ]
    self.assertEqual(expect, issues)

  def test_unused_example_script(self):
    write_script(self.examples_dir, 'A/A_B.js')
    write_script(self.examples_dir, 'MODIS/MODIS_006_TYPO.js')

    issues = list(Check.run([collection_node('A/B')]))
    expect = [
        Check.new_issue(
            UNKNOWN_NODE, 'Unused example script: MODIS/MODIS_006_TYPO.js'
        )
    ]
    self.assertEqual(expect, issues)

  def test_unused_preview_script(self):
    write_script(self.previews_dir, 'A/A_ORPHAN_preview.js')

    issues = list(Check.run([collection_node('A/B')]))
    expect = [
        Check.new_issue(
            UNKNOWN_NODE, 'Unused preview script: A/A_ORPHAN_preview.js'
        )
    ]
    self.assertEqual(expect, issues)

  def test_misplaced_nesting_depth_rejected(self):
    write_script(self.examples_dir, 'A_B.js')
    write_script(self.examples_dir, 'A/sub/A_B.js')

    issues = list(Check.run([collection_node('A/B')]))
    expect = [
        Check.new_issue(UNKNOWN_NODE, 'Unused example script: A/sub/A_B.js'),
        Check.new_issue(UNKNOWN_NODE, 'Unused example script: A_B.js'),
    ]
    self.assertEqual(expect, issues)

  def test_featureview_script_requires_table_collection(self):
    write_script(self.examples_dir, 'A/A_B_FeatureView.js')
    write_script(self.examples_dir, 'C/C_D_FeatureView.js')

    nodes = [
        collection_node('A/B', gee_type=IMAGE),
        collection_node(
            'C/D',
            gee_type=TABLE,
            stac_data={'gee:skip_featureview_generation': True},
        ),
    ]
    issues = list(Check.run(nodes))
    expect = [
        Check.new_issue(
            UNKNOWN_NODE, 'Unused example script: A/A_B_FeatureView.js'
        )
    ]
    self.assertEqual(expect, issues)

  def test_exempt_collections_cannot_claim_scripts(self):
    write_script(self.examples_dir, 'TEMPLATE/TEMPLATE_IMAGE.js')
    write_script(self.examples_dir, 'GOOGLE/GOOGLE_GLOBAL_CCDC_V1.js')

    nodes = [
        collection_node('TEMPLATE/IMAGE'),
        collection_node('GOOGLE/GLOBAL_CCDC/V1'),
    ]
    issues = list(Check.run(nodes))
    expect = [
        Check.new_issue(
            UNKNOWN_NODE,
            'Unused example script: GOOGLE/GOOGLE_GLOBAL_CCDC_V1.js',
        ),
        Check.new_issue(
            UNKNOWN_NODE, 'Unused example script: TEMPLATE/TEMPLATE_IMAGE.js'
        ),
    ]
    self.assertEqual(expect, issues)

  def test_incomplete_non_template_collection_allows_scripts(self):
    write_script(self.examples_dir, 'A/A_WIP.js')
    write_script(self.previews_dir, 'A/A_WIP_preview.js')

    issues = list(
        Check.run(
            [collection_node('A/WIP', stac_data={'gee:status': 'incomplete'})]
        )
    )
    self.assertEqual(0, len(issues))

  def test_malformed_ids_skipped_safely(self):
    write_script(self.examples_dir, 'A/A_B.js')
    write_script(self.examples_dir, '_A.js')

    nodes = [
        collection_node(None),
        collection_node(123),
        collection_node(''),
        collection_node('projects/'),
        collection_node('projects//A'),
        collection_node('projects/./A'),
        collection_node('/A'),
        collection_node('./A'),
        collection_node('../A'),
        collection_node(stac.UNKNOWN_ID + 'bad.json'),
        collection_node('A/B'),
    ]
    issues = list(Check.run(nodes))
    expect = [Check.new_issue(UNKNOWN_NODE, 'Unused example script: _A.js')]
    self.assertEqual(expect, issues)

  def test_catalog_node_does_not_claim_script(self):
    write_script(self.examples_dir, 'A/A.js')

    issues = list(Check.run([stac.Node('A', FILE_PATH, CATALOG, NONE, {})]))
    expect = [Check.new_issue(UNKNOWN_NODE, 'Unused example script: A/A.js')]
    self.assertEqual(expect, issues)

  def test_missing_examples_or_previews_root_raises(self):
    self.mock_examples_root.return_value = self.examples_dir / 'missing'
    with self.assertRaises(FileNotFoundError):
      list(Check.run([]))

    self.mock_examples_root.return_value = self.examples_dir
    self.mock_previews_root.return_value = self.previews_dir / 'missing'
    with self.assertRaises(FileNotFoundError):
      list(Check.run([]))


if __name__ == '__main__':
  absltest.main()
