"""Tests for version_links."""

import pathlib
from typing import Optional

from checker import stac
from checker.tree import version_links
from absl.testing import absltest

Check = version_links.Check

CATALOG = stac.StacType.CATALOG
COLLECTION = stac.StacType.COLLECTION
IMAGE = stac.GeeType.IMAGE
NONE = stac.GeeType.NONE

HREF = version_links.HREF
LINKS = version_links.LINKS
PREFIX = version_links.PREFIX
REL = version_links.REL
SELF = version_links.SELF
TITLE = version_links.TITLE

LATEST = version_links.LATEST
PREDECESSOR = version_links.PREDECESSOR
SUCCESSOR = version_links.SUCCESSOR

COLLECTION_DATA = {LINKS: [
    {REL: SELF, HREF: PREFIX + 'AAFC/AAFC_ACI.json'}]}


COLLECTION_ID = 'AAFC/AAFC_ACI'
FILE_PATH = pathlib.Path('test/path/should/be/ignored')


def collection_node(catalog_stac) -> stac.Node:
  return stac.Node(COLLECTION_ID, FILE_PATH, COLLECTION, IMAGE, catalog_stac)


def _node(
    dataset_id: str,
    links: list[object],
    status: Optional[str] = None,
    node_type: stac.StacType = COLLECTION,
) -> stac.Node:
  data: dict[str, object] = {LINKS: links}
  if status is not None:
    data[stac.GEE_STATUS] = status
  gee_type = IMAGE if node_type == COLLECTION else NONE
  return stac.Node(dataset_id, FILE_PATH, node_type, gee_type, data)


def _link(
    rel: str, rel_path: str, title: Optional[str] = None
) -> dict[str, str]:
  result = {REL: rel, HREF: PREFIX + rel_path + '.json'}
  if title is not None:
    result[TITLE] = title
  return result


class VersionLinksTest(absltest.TestCase):

  def test_valid(self):
    nodes = [
        collection_node(COLLECTION_DATA),
        collection_node({LINKS: [
            {REL: SUCCESSOR, HREF: PREFIX + 'AAFC/AAFC_ACI.json'}]})
    ]
    issues = list(Check.run(nodes))
    self.assertEqual(0, len(issues))

  def test_valid_version_chain(self):
    v1 = _node(
        'AAFC/V1',
        [
            _link(SELF, 'AAFC/AAFC_V1'),
            _link(SUCCESSOR, 'AAFC/AAFC_V2', 'AAFC/V2'),
            _link(LATEST, 'AAFC/AAFC_V3', 'AAFC/V3'),
        ],
        status='deprecated',
    )
    v2 = _node(
        'AAFC/V2',
        [
            _link(SELF, 'AAFC/AAFC_V2'),
            _link(PREDECESSOR, 'AAFC/AAFC_V1', 'AAFC/V1'),
            _link(SUCCESSOR, 'AAFC/AAFC_V3', 'AAFC/V3'),
            _link(LATEST, 'AAFC/AAFC_V3', 'AAFC/V3'),
        ],
        status='deprecated',
    )
    v3 = _node(
        'AAFC/V3',
        [
            _link(SELF, 'AAFC/AAFC_V3'),
            _link(PREDECESSOR, 'AAFC/AAFC_V2', 'AAFC/V2'),
            _link(LATEST, 'AAFC/AAFC_V3', 'AAFC/V3'),
        ],
    )
    issues = list(Check.run([v1, v2, v3]))
    self.assertEqual(0, len(issues))

  def test_valid_deprecated_to_beta_latest(self):
    v1 = _node(
        'AAFC/V1',
        [
            _link(SELF, 'AAFC/AAFC_V1'),
            _link(SUCCESSOR, 'AAFC/AAFC_V2', 'AAFC/V2'),
            _link(LATEST, 'AAFC/AAFC_V2', 'AAFC/V2'),
        ],
        status='deprecated',
    )
    v2 = _node(
        'AAFC/V2',
        [
            _link(SELF, 'AAFC/AAFC_V2'),
            _link(PREDECESSOR, 'AAFC/AAFC_V1', 'AAFC/V1'),
            _link(LATEST, 'AAFC/AAFC_V2', 'AAFC/V2'),
        ],
        status='beta',
    )
    issues = list(Check.run([v1, v2]))
    self.assertEqual(0, len(issues))

  def test_no_nodes(self):
    issues = list(Check.run([]))
    self.assertEqual(0, len(issues))

  def test_empty_node(self):
    # The node/links checker handles these.
    issues = list(Check.run([collection_node({})]))
    self.assertEqual(0, len(issues))

  def test_links_not_list(self):
    # The node/links checker handles these.
    issues = list(Check.run([collection_node({LINKS: 'not a list'})]))
    self.assertEqual(0, len(issues))

  def test_catalog_node_ignored(self):
    catalog = _node(
        'AAFC',
        [
            _link(SELF, 'AAFC/catalog'),
            _link(SUCCESSOR, 'DOES/NOT_EXIST', 'DOES/NOT_EXIST'),
        ],
        node_type=CATALOG,
    )
    issues = list(Check.run([catalog]))
    self.assertEqual(0, len(issues))

  def test_does_not_exist_successor(self):
    bad_node = collection_node({LINKS: [
        {REL: SUCCESSOR, HREF: PREFIX + 'DOES/NOT_EXIST.json'}]})
    nodes = [collection_node(COLLECTION_DATA), bad_node]
    issues = list(Check.run(nodes))
    message = 'successor-version url has no destination: DOES/NOT_EXIST'
    expect = [Check.new_issue(bad_node, message)]
    self.assertEqual(expect, issues)

  def test_version_link_to_catalog_target(self):
    catalog = _node(
        'AAFC',
        [_link(SELF, 'AAFC/catalog')],
        node_type=CATALOG,
    )
    bad_node = _node(
        'AAFC/V1',
        [
            _link(SELF, 'AAFC/AAFC_V1'),
            _link(SUCCESSOR, 'AAFC/catalog', 'AAFC'),
        ],
    )
    issues = list(Check.run([catalog, bad_node]))
    expect = [
        Check.new_issue(
            bad_node,
            'successor-version must point to a Collection: AAFC/catalog',
        )
    ]
    self.assertEqual(expect, issues)

  def test_self_loop_predecessor_and_successor(self):
    bad_node = _node(
        'AAFC/V1',
        [
            _link(SELF, 'AAFC/AAFC_V1'),
            _link(LATEST, 'AAFC/AAFC_V1', 'AAFC/V1'),
            _link(PREDECESSOR, 'AAFC/AAFC_V1', 'AAFC/V1'),
            _link(SUCCESSOR, 'AAFC/AAFC_V1', 'AAFC/V1'),
        ],
    )
    issues = list(Check.run([bad_node]))
    expect = [
        Check.new_issue(
            bad_node, 'predecessor-version cannot point to self: AAFC/AAFC_V1'
        ),
        Check.new_issue(
            bad_node, 'successor-version cannot point to self: AAFC/AAFC_V1'
        ),
    ]
    self.assertEqual(expect, issues)

  def test_title_mismatch(self):
    v2 = _node('AAFC/V2', [_link(SELF, 'AAFC/AAFC_V2')])
    bad_node = _node(
        'AAFC/V1',
        [
            _link(SELF, 'AAFC/AAFC_V1'),
            _link(SUCCESSOR, 'AAFC/AAFC_V2', 'AAFC/WRONG'),
        ],
    )
    issues = list(Check.run([v2, bad_node]))
    expect = [
        Check.new_issue(
            bad_node,
            'successor-version title "AAFC/WRONG" does not match target id'
            ' "AAFC/V2"',
        )
    ]
    self.assertEqual(expect, issues)

  def test_target_incomplete(self):
    draft = _node(
        'AAFC/V2',
        [_link(SELF, 'AAFC/AAFC_V2')],
        status='incomplete',
    )
    bad_node = _node(
        'AAFC/V1',
        [
            _link(SELF, 'AAFC/AAFC_V1'),
            _link(LATEST, 'AAFC/AAFC_V2', 'AAFC/V2'),
            _link(PREDECESSOR, 'AAFC/AAFC_V2', 'AAFC/V2'),
            _link(SUCCESSOR, 'AAFC/AAFC_V2', 'AAFC/V2'),
        ],
    )
    issues = list(Check.run([draft, bad_node]))
    expect = [
        Check.new_issue(
            bad_node,
            'latest-version cannot point to an incomplete dataset: AAFC/V2',
        ),
        Check.new_issue(
            bad_node,
            'predecessor-version cannot point to an incomplete dataset:'
            ' AAFC/V2',
        ),
        Check.new_issue(
            bad_node,
            'successor-version cannot point to an incomplete dataset: AAFC/V2',
        ),
    ]
    self.assertEqual(expect, issues)

  def test_latest_pointing_to_deprecated(self):
    v1 = _node(
        'AAFC/V1',
        [
            _link(SELF, 'AAFC/AAFC_V1'),
            _link(SUCCESSOR, 'AAFC/AAFC_V2', 'AAFC/V2'),
            _link(LATEST, 'AAFC/AAFC_V2', 'AAFC/V2'),
        ],
        status='deprecated',
    )
    v2 = _node(
        'AAFC/V2',
        [
            _link(SELF, 'AAFC/AAFC_V2'),
            _link(PREDECESSOR, 'AAFC/AAFC_V1', 'AAFC/V1'),
            _link(LATEST, 'AAFC/AAFC_V2', 'AAFC/V2'),
        ],
        status='deprecated',
    )
    issues = list(Check.run([v1, v2]))
    expect = [
        Check.new_issue(
            v1,
            'latest-version cannot point to a deprecated dataset: AAFC/V2',
        ),
        Check.new_issue(
            v2,
            'latest-version cannot point to a deprecated dataset: AAFC/V2',
        ),
    ]
    self.assertEqual(expect, issues)

  def test_duplicate_self_url(self):
    dup1 = _node('AAFC/V2_A', [_link(SELF, 'AAFC/AAFC_V2')])
    dup2 = _node('AAFC/V2_B', [_link(SELF, 'AAFC/AAFC_V2')])
    v1 = _node(
        'AAFC/V1',
        [
            _link(SELF, 'AAFC/AAFC_V1'),
            _link(SUCCESSOR, 'AAFC/AAFC_V2', 'AAFC/V2_A'),
        ],
    )
    issues = list(Check.run([dup1, dup2, v1]))
    expect = [
        Check.new_issue(dup1, 'duplicate self url: AAFC/AAFC_V2'),
        Check.new_issue(dup2, 'duplicate self url: AAFC/AAFC_V2'),
        Check.new_issue(
            v1,
            'successor-version url has multiple destinations: AAFC/AAFC_V2',
        ),
    ]
    self.assertEqual(expect, issues)

  def test_malformed_links_ignored(self):
    malformed = _node(
        'AAFC/V1',
        [
            'not a dict',
            {REL: SELF, HREF: 123},
            _link(SELF, 'AAFC/AAFC_V1'),
            {REL: SUCCESSOR, HREF: 456},
            {
                REL: SUCCESSOR,
                HREF: PREFIX + 'AAFC/AAFC_ACI.json',
                TITLE: 789,
            },
            _link(PREDECESSOR, 'AAFC/AAFC_V1', 'AAFC/V1'),
        ],
    )
    issues = list(Check.run([collection_node(COLLECTION_DATA), malformed]))
    expect = [
        Check.new_issue(
            malformed,
            'predecessor-version cannot point to self: AAFC/AAFC_V1',
        )
    ]
    self.assertEqual(expect, issues)

  def test_self_url_missing_links(self):
    self.assertEqual(
        version_links.NO_SELF_URL, version_links.self_url(collection_node({}))
    )

  def test_no_self_url_does_not_match_as_destination(self):
    other = _node('AAFC/V2', [])
    bad_node = _node(
        'AAFC/V1',
        [{REL: SUCCESSOR, HREF: version_links.NO_SELF_URL}],
    )
    issues = list(Check.run([other, bad_node]))
    expect = [
        Check.new_issue(
            bad_node,
            'successor-version url has no destination: '
            + version_links.NO_SELF_URL,
        )
    ]
    self.assertEqual(expect, issues)


if __name__ == '__main__':
  absltest.main()
