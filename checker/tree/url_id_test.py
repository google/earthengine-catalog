"""Tests for uniqueness of URL-suitable ids."""

import pathlib

from absl.testing import absltest
from checker import stac
from checker.tree import url_id

Check = url_id.Check

COLLECTION = stac.StacType.COLLECTION
IMAGE = stac.GeeType.IMAGE

ID = 'a/collection'
FILE_PATH = pathlib.Path('test/path/should/be/ignored')


class TitleTest(absltest.TestCase):

  def test_valid(self):
    stac_data_a = {'id': 'ID A'}
    collection_a = stac.Node(ID, FILE_PATH, COLLECTION, IMAGE, stac_data_a)  # pyrefly: ignore[bad-argument-type]
    stac_data_b = {'id': 'ID B'}
    collection_b = stac.Node(ID, FILE_PATH, COLLECTION, IMAGE, stac_data_b)  # pyrefly: ignore[bad-argument-type]

    nodes = [collection_a, collection_b]
    issues = list(Check.run(nodes))
    self.assertEqual(0, len(issues))

  def test_catch_duplicate(self):
    stac_data_a = {'id': 'X/Y_Z'}
    collection_a = stac.Node(ID, FILE_PATH, COLLECTION, IMAGE, stac_data_a)  # pyrefly: ignore[bad-argument-type]
    stac_data_b = {'id': 'X_Y/Z'}
    collection_b = stac.Node(ID, FILE_PATH, COLLECTION, IMAGE, stac_data_b)  # pyrefly: ignore[bad-argument-type]

    nodes = [collection_a, collection_b]
    issues = list(Check.run(nodes))
    expect = [
        Check.new_issue(
            collection_a, 'Non-unique URL-suitable id: "X/Y_Z" becomes "X_Y_Z"'
        ),
        Check.new_issue(
            collection_a, 'Non-unique URL-suitable id: "X_Y/Z" becomes "X_Y_Z"'
        ),
    ]
    self.assertEqual(expect, issues)

  def test_malformed_ids(self):
    with self.assertRaises(KeyError):
      list(Check.run([stac.Node(ID, FILE_PATH, COLLECTION, IMAGE, {})]))
    with self.assertRaises(AssertionError):
      list(
          Check.run([
              stac.Node(ID, FILE_PATH, COLLECTION, IMAGE, {'id': ''})  # pyrefly: ignore[bad-argument-type]
          ])
      )

    nodes = [
        stac.Node(ID, FILE_PATH, COLLECTION, IMAGE, {'id': None}),  # pyrefly: ignore[bad-argument-type]
        stac.Node(ID, FILE_PATH, COLLECTION, IMAGE, {'id': 'None'}),  # pyrefly: ignore[bad-argument-type]
        stac.Node(ID, FILE_PATH, COLLECTION, IMAGE, {'id': 123}),  # pyrefly: ignore[bad-argument-type]
        stac.Node(ID, FILE_PATH, COLLECTION, IMAGE, {'id': '123'}),  # pyrefly: ignore[bad-argument-type]
        stac.Node(ID, FILE_PATH, COLLECTION, IMAGE, {'id': 'projects/'}),  # pyrefly: ignore[bad-argument-type]
        stac.Node(ID, FILE_PATH, COLLECTION, IMAGE, {'id': 'A//B'}),  # pyrefly: ignore[bad-argument-type]
        stac.Node(ID, FILE_PATH, COLLECTION, IMAGE, {'id': 'projects/..'}),  # pyrefly: ignore[bad-argument-type]
        stac.Node(ID, FILE_PATH, COLLECTION, IMAGE, {'id': 'A\\B'}),  # pyrefly: ignore[bad-argument-type]
        stac.Node(ID, FILE_PATH, COLLECTION, IMAGE, {'id': 'X/Y_Z'}),  # pyrefly: ignore[bad-argument-type]
        stac.Node(ID, FILE_PATH, COLLECTION, IMAGE, {'id': 'X_Y/Z'}),  # pyrefly: ignore[bad-argument-type]
    ]
    issues = list(Check.run(nodes))
    expect = [
        Check.new_issue(
            nodes[0], 'Non-unique URL-suitable id: "None" becomes "None"'
        ),
        Check.new_issue(
            nodes[1], 'Non-unique URL-suitable id: "None" becomes "None"'
        ),
        Check.new_issue(
            nodes[2], 'Non-unique URL-suitable id: "123" becomes "123"'
        ),
        Check.new_issue(
            nodes[3], 'Non-unique URL-suitable id: "123" becomes "123"'
        ),
        Check.new_issue(
            nodes[-2], 'Non-unique URL-suitable id: "X/Y_Z" becomes "X_Y_Z"'
        ),
        Check.new_issue(
            nodes[-1], 'Non-unique URL-suitable id: "X_Y/Z" becomes "X_Y_Z"'
        ),
    ]
    self.assertEqual(expect, issues)

if __name__ == '__main__':
  absltest.main()
