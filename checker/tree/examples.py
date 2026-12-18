"""Checks for unused and case-colliding example scripts across collections.

Every JavaScript file under examples/ must correspond to a STAC Collection in
the catalog using one of:
- <subdir>/<id_with_underscores>.js
- <subdir>/<id_with_underscores>_FeatureView.js (for gee:type="table" only)
- <subdir>/<id_with_underscores>_preview.js
where <subdir> is the first segment of `id` (or the second segment for
`projects/<project>/...`) and `/` is replaced with `_`.
"""

from typing import Iterator

from checker import stac


def _is_valid_script_collection(node: stac.Node) -> bool:
  """Returns True if node can legitimately own example or preview scripts."""
  if node.type != stac.StacType.COLLECTION:
    return False
  if (
      not isinstance(node.id, str)
      or not node.id
      or node.id.startswith(stac.UNKNOWN_ID)
      or node.id.startswith('TEMPLATE')
      or node.id in stac.EXAMPLES_EXEMPT_IDS
  ):
    return False
  subdir = stac.collection_subdir(node.id)
  if not subdir or subdir in ('.', '..'):
    return False
  return True


class Check(stac.TreeCheck):
  """Checks that every example and preview script belongs to a collection."""
  name = 'examples_tree'

  @classmethod
  def _check_scripts(
      cls,
      actual_paths: list[str],
      expected_paths: set[str],
      kind: str,
      unknown_node: stac.Node,
  ) -> Iterator[stac.Issue]:
    seen_by_lower: dict[str, str] = {}
    for rel_path in actual_paths:
      lower_path = rel_path.lower()
      if lower_path in seen_by_lower:
        yield cls.new_issue(
            unknown_node,
            f'Duplicate {kind} script differing only by case: '
            f'{seen_by_lower[lower_path]} and {rel_path}',
        )
      else:
        seen_by_lower[lower_path] = rel_path
      normalized = stac.normalize_example_path(rel_path)
      if normalized not in expected_paths:
        yield cls.new_issue(unknown_node, f'Unused {kind} script: {rel_path}')

  @classmethod
  def run(cls, nodes: list[stac.Node]) -> Iterator[stac.Issue]:
    expected_scripts: set[str] = set()
    expected_previews: set[str] = set()
    for node in nodes:
      if not _is_valid_script_collection(node):
        continue
      paths = stac.example_paths_for_id(node.id)
      expected_scripts.add(paths.example)
      if node.gee_type == stac.GeeType.TABLE:
        expected_scripts.add(paths.feature_view)
      expected_previews.add(paths.preview)

    actual_scripts = stac.list_example_scripts(stac.examples_root())
    actual_previews = stac.list_preview_scripts(stac.previews_root())

    unknown_node = stac.Node(
        stac.UNKNOWN_ID,
        stac.UNKNOWN_PATH,
        stac.StacType.COLLECTION,
        stac.GeeType.NONE,
        {},
    )

    yield from cls._check_scripts(
        actual_scripts, expected_scripts, 'example', unknown_node
    )
    yield from cls._check_scripts(
        actual_previews, expected_previews, 'preview', unknown_node
    )
