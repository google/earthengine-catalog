"""Tests for id_field."""

import pathlib
from unittest import mock

from absl.testing import absltest
from checker import node
from checker import stac
from checker import test_utils
from checker.node import examples
from checker.node import file_path
from checker.node import gee_status
from checker.node import id_field

ID = 'id'
UNKNOWN_ID = '> UNKNOWN ID: '


class IdFieldCatalogTest(test_utils.NodeTest):

  def setUp(self):
    super().setUp()
    self.check = id_field.Check  # pyrefly: ignore[bad-assignment]

  def test_valid_id(self):
    id_list = ['A', 'b', 'c_d', 'd-f', 'g' * 50, 'FIRMS', 'NASA']
    for dataset_id in id_list:
      self.assert_catalog({ID: dataset_id}, dataset_id=dataset_id)

  def test_no_id(self):
    self.assert_catalog({}, 'Missing: id', dataset_id=UNKNOWN_ID)

  def test_id_not_str(self):
    self.assert_catalog({ID: 603}, 'id must be a str', dataset_id=UNKNOWN_ID)

  def test_empty_id(self):
    self.assert_catalog({ID: ''}, 'Empty id', dataset_id=UNKNOWN_ID)

  def test_cannot_start_with_slash(self):
    # pathlib is tripped up by a leading slash, so we catch it early.
    dataset_id = '/'
    message = f'id cannot start with "{dataset_id}"'
    self.assert_catalog({ID: dataset_id}, message, dataset_id=dataset_id)

  def test_bad_start_character(self):
    dataset_id = '^bad_start_character'
    message = 'id part not valid: "^bad_start_character"'
    self.assert_catalog({ID: dataset_id}, message, dataset_id=dataset_id)

  def test_bad_middle_character(self):
    dataset_id = 'bad$character'
    message = 'id part not valid: "bad$character"'
    self.assert_catalog({ID: dataset_id}, message, dataset_id=dataset_id)

  def test_trailing_slash(self):
    dataset_id = 'A/'
    self.assert_catalog({ID: dataset_id}, dataset_id=dataset_id)


class IdFieldCollectionTest(test_utils.NodeTest):

  def setUp(self):
    super().setUp()
    self.check = id_field.Check  # pyrefly: ignore[bad-assignment]

  def test_valid_id(self):
    # TODO(schwehr): The top level of catalogs
    id_list = [
        'a/b', 'a/b/c', '0/1/2', 'A/B_C/V2', 'A/B-C', 'a/' + 'b' * 50,
        '1/2/3/4/5/6/7/8', 'USGS/a', 'USGS/b/c', 'FIRMS']
    for dataset_id in id_list:
      self.assert_collection({ID: dataset_id}, dataset_id=dataset_id)

  def test_no_top_level(self):
    # 'FIRMS' is the only exception.
    dataset_id = 'ab'
    message = f'id length less than 2 for collection: {dataset_id}: 1'
    self.assert_collection({ID: dataset_id}, message, dataset_id=dataset_id)

  def test_bad_first_character(self):
    dataset_id = 'a/_'
    message = 'id part not valid: "_"'
    self.assert_collection({ID: dataset_id}, message, dataset_id=dataset_id)

  def test_bad_middleharacter(self):
    dataset_id = 'a/b.c'
    message = 'id part not valid: "b.c"'
    self.assert_collection({ID: dataset_id}, message, dataset_id=dataset_id)

  def test_part_too_long(self):
    part2 = 'b' * 52
    dataset_id = 'a/' + part2
    message = f'id part not valid: "{part2}"'
    self.assert_collection({ID: dataset_id}, message, dataset_id=dataset_id)

  def test_too_deep(self):
    dataset_id = '1/2/3/4/5/6/7/8/9'
    message = 'id length greater than 8 for collection: 1/2/3/4/5/6/7/8/9: 9'
    self.assert_collection({ID: dataset_id}, message, dataset_id=dataset_id)

  def test_multiple_issues(self):
    dataset_id = '1/2/3/4/5/6/7/8/9/$'
    messages = [
        'id part not valid: "$"',
        'id length greater than 8 for collection: 1/2/3/4/5/6/7/8/9/$: 10']
    self.assert_collection({ID: dataset_id}, messages, dataset_id=dataset_id)

  def test_empty_segments(self):
    for dataset_id in ('A/B/', 'A//B', 'projects//A'):
      self.assert_collection({ID: dataset_id}, dataset_id=dataset_id)


class RunChecksMalformedIdTest(absltest.TestCase):

  def setUp(self):
    super().setUp()
    self.enter_context(
        mock.patch.object(
            gee_status,
            'get_added_jsonnet_files',
            return_value=[],
            autospec=True,
        )
    )
    self.enter_context(mock.patch.object(examples.Check, 'scripts', set()))
    self.enter_context(
        mock.patch.object(examples.Check, 'preview_scripts', set())
    )
    self.enter_context(
        mock.patch.object(examples, 'load', return_value=set(), autospec=True)
    )
    self.enter_context(
        mock.patch.object(
            examples, 'load_previews', return_value=set(), autospec=True
        )
    )

  def test_malformed_ids_in_run_checks(self):
    cases = [
        ('', 'Empty id', None),
        (123, 'id must be a str', None),
        ('/A/B', 'id cannot start with "/"', '_A_B.json'),
        ('A//B', None, 'A/A__B.json'),
        ('A/B/', None, 'A/A_B_.json'),
        ('A/./B', None, 'A/A_._B.json'),
        (
            'projects/',
            'id length less than 2 for collection: projects/: 1',
            'projects_.json',
        ),
        ('projects/..', 'id part not valid: ".."', '../projects_...json'),
        ('A/B\\C', 'id part not valid: "B\\C"', 'A/A_B\\C.json'),
        ('A/B\x00C', 'id part not valid: "B\x00C"', 'A/A_B\x00C.json'),
    ]
    for dataset_id, expected_id_message, expected_path in cases:
      stac_data: dict[str, object] = {'type': 'Collection', ID: dataset_id}
      stac_node = stac.Node(
          dataset_id,  # pyrefly: ignore[bad-argument-type]
          pathlib.Path('A/A_B.json'),
          stac.StacType.COLLECTION,
          stac.GeeType.IMAGE,
          stac_data,
      )
      if expected_id_message is None:
        expected_id_issues = []
      else:
        expected_id_issues = [
            id_field.Check.new_issue(stac_node, expected_id_message)
        ]
      if expected_path is None:
        expected_file_path_issues = []
      else:
        expected_file_path_issues = [
            file_path.Check.new_issue(
                stac_node,
                f'Collection: expected 1-level path: {expected_path} '
                'found: A/A_B.json',
            )
        ]
      self.assertEqual(
          expected_file_path_issues,
          list(node.run_checks(stac_node, ['file_path'])),
      )
      if isinstance(dataset_id, str):
        issues = list(node.run_checks(stac_node, []))
        self.assertGreater(len(issues), 1)
        id_check_name = id_field.Check.new_issue(stac_node, '').check_name
        id_issues = [i for i in issues if i.check_name == id_check_name]
        self.assertEqual(expected_id_issues, id_issues)
        for issue in expected_file_path_issues:
          self.assertIn(issue, issues)
      else:
        self.assertEqual(
            expected_id_issues, list(node.run_checks(stac_node, ['id']))
        )
        with self.assertRaises(AttributeError):
          list(node.run_checks(stac_node, []))


if __name__ == '__main__':
  absltest.main()
