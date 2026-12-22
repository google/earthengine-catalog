"""Runs all the tree checks."""

from typing import Iterator

from checker import stac
from checker.tree import dangling_pointer
from checker.tree import examples
from checker.tree import keywords
from checker.tree import parent_child
from checker.tree import title
from checker.tree import url_id
from checker.tree import version_links

_CHECKS = [
    dangling_pointer.Check,
    examples.Check,
    keywords.Check,
    parent_child.Check,
    title.Check,
    url_id.Check,
    version_links.Check,
]


def run_checks(
    nodes: list[stac.Node], checks: list[str]) -> Iterator[stac.Issue]:
  """Runs all checks on that operate on the tree of STAC nodes."""

  for check in _CHECKS:
    if checks and check.name not in checks:
      continue
    yield from check.run(nodes)
