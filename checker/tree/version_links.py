"""Checks for version links across STAC Collections.

Checks that:
- `self` link URLs are unique across STAC nodes, and
- every version link (`latest-version`, `predecessor-version`,
  `successor-version`) on a STAC Collection:
  - resolves to a single existing STAC Collection node,
  - does not form a self-loop for `predecessor-version` or
    `successor-version`,
  - when `title` is present, matches the target collection's `id` (missing
    or non-string titles are checked by `node/version_extension` and
    `node/links`),
  - does not point to an `incomplete` dataset, and
  - does not point a `latest-version` link to a `deprecated` dataset
    (deprecated collections may still point to `beta` replacements).
"""

import dataclasses
from typing import Iterator, Optional

from checker import stac

COLLECTION = stac.StacType.COLLECTION

REL = 'rel'
HREF = 'href'
LINKS = 'links'
SELF = 'self'
TITLE = 'title'

LATEST = 'latest-version'
PREDECESSOR = 'predecessor-version'
SUCCESSOR = 'successor-version'
VERSION_REL = frozenset({LATEST, PREDECESSOR, SUCCESSOR})

PREFIX = 'https://storage.googleapis.com/earthengine-stac/catalog/'
SUFFIX = '.json'
NO_SELF_URL = 'No self url found'


@dataclasses.dataclass(frozen=True)
class _VersionLink:
  """Normalized fields extracted from one STAC version link object."""

  rel: str
  url: str
  title: Optional[str]


def _normalize_url(href: str) -> str:
  return href.removeprefix(PREFIX).removesuffix(SUFFIX)


def _version_link_entries(node: stac.Node) -> Iterator[_VersionLink]:
  """Yields normalized version links for a node."""
  links = node.stac.get(LINKS)
  if not isinstance(links, list):
    return
  for link in links:
    if not isinstance(link, dict):
      continue
    rel = link.get(REL)
    href = link.get(HREF)
    if isinstance(rel, str) and rel in VERSION_REL and isinstance(href, str):
      title = link.get(TITLE)
      yield _VersionLink(
          rel=rel,
          url=_normalize_url(href),
          title=title if isinstance(title, str) else None,
      )


def self_url(node: stac.Node) -> str:
  """Returns the normalized self link URL for a node, or NO_SELF_URL."""
  links = node.stac.get(LINKS)
  if not isinstance(links, list):
    return NO_SELF_URL
  for link in links:
    if not isinstance(link, dict):
      continue
    href = link.get(HREF)
    if link.get(REL) == SELF and isinstance(href, str):
      return _normalize_url(href)
  return NO_SELF_URL


class Check(stac.TreeCheck):
  """Checks version link destinations and lifecycle invariants."""

  name = 'version_links'

  @classmethod
  def run(cls, nodes: list[stac.Node]) -> Iterator[stac.Issue]:
    # Nodes without links will cause an error in the 'required' check
    nodes = [
        node
        for node in nodes
        if LINKS in node.stac and isinstance(node.stac[LINKS], list)
    ]

    nodes_by_url: dict[str, list[stac.Node]] = {}
    for node in nodes:
      url = self_url(node)
      if url != NO_SELF_URL:
        nodes_by_url.setdefault(url, []).append(node)

    for url, matching_nodes in nodes_by_url.items():
      if len(matching_nodes) > 1:
        for node in matching_nodes:
          yield cls.new_issue(node, f'duplicate self url: {url}')

    for node in nodes:
      if node.type != COLLECTION:
        continue
      for link in _version_link_entries(node):
        targets = nodes_by_url.get(link.url)
        if not targets:
          yield cls.new_issue(
              node, f'{link.rel} url has no destination: {link.url}'
          )
          continue
        if len(targets) > 1:
          yield cls.new_issue(
              node, f'{link.rel} url has multiple destinations: {link.url}'
          )
          continue
        target = targets[0]
        if target.type != COLLECTION:
          yield cls.new_issue(
              node,
              f'{link.rel} must point to a {COLLECTION.value}: {link.url}',  # pyrefly: ignore[missing-attribute]
          )
          continue
        if link.rel in (PREDECESSOR, SUCCESSOR) and target is node:
          yield cls.new_issue(
              node, f'{link.rel} cannot point to self: {link.url}'
          )
        if link.title is not None and link.title != target.id:
          yield cls.new_issue(
              node,
              f'{link.rel} title "{link.title}" does not match target id'
              f' "{target.id}"',
          )
        target_status = target.stac.get(stac.GEE_STATUS)
        if target_status == stac.Status.INCOMPLETE.value:  # pyrefly: ignore[missing-attribute]
          yield cls.new_issue(
              node,
              f'{link.rel} cannot point to an incomplete dataset: {target.id}',
          )
        if (
            link.rel == LATEST
            and target_status == stac.Status.DEPRECATED.value  # pyrefly: ignore[missing-attribute]
        ):
          yield cls.new_issue(
              node,
              f'{LATEST} cannot point to a deprecated dataset: {target.id}',
          )
