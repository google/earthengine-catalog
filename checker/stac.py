"""Load STAC entries for the Earth Engine public data catalog.

NOTE: FIRMS catalog and FIRMS collection have the same id.
"""

from collections.abc import Collection
import dataclasses
import enum
import json
import pathlib
import sys
from typing import Iterator, Optional, Union
import unicodedata

import os

GEE_TYPE = 'gee:type'
GEE_STATUS = 'gee:status'
TYPE = 'type'
# This is an intentionally invalid dataset_id.
UNKNOWN_ID = '> UNKNOWN ID: '
UNKNOWN_PATH = pathlib.Path('> UNKNOWN PATH')

# List loaded from non_commercial_datasets.jsonnet
NON_COMMERCIAL_LIST = []

# List loaded from share_alike_datasets.jsonnet
SHARE_ALIKE_LIST = []

SKIP_FEATUREVIEW_GENERATION = 'gee:skip_featureview_generation'

CHECKER_CODE_ROOT = 'https://github.com/google/earthengine-catalog/blob/main'

# Legacy id for a top-level dataset
FIRMS = 'FIRMS'

# Datasets not planned to be made public that intentionally have no examples.
EXAMPLES_EXEMPT_IDS = frozenset({'GOOGLE/GLOBAL_CCDC/V1'})


_StrEnum = (
    (enum.StrEnum,) if sys.version_info[:2] >= (3, 11) else (str, enum.Enum)
)


class StacType(*_StrEnum):  # pyrefly: ignore[invalid-inheritance]
  CATALOG = 'Catalog'
  COLLECTION = 'Collection'


class GeeType(*_StrEnum):  # pyrefly: ignore[invalid-inheritance]
  """Valid values for the gee:type field."""

  IMAGE = 'image'
  IMAGE_COLLECTION = 'image_collection'
  TABLE = 'table'
  TABLE_COLLECTION = 'table_collection'
  FOLDER = 'folder'
  BIGQUERY_TABLE = 'bigquery_table'
  # For catalogs
  NONE = 'none'

  @classmethod
  def allowed_collection_types(cls):
    return frozenset(x.value for x in cls if x != cls.NONE)


class Status(*_StrEnum):  # pyrefly: ignore[invalid-inheritance]
  BETA = 'beta'
  DEPRECATED = 'deprecated'
  INCOMPLETE = 'incomplete'
  READY = 'ready'

  @classmethod
  def allowed_statuses(cls):
    return frozenset(x.value for x in cls)


def data_root() -> pathlib.Path:
  return (
      pathlib.Path(os.path.dirname(__file__)) /
      '..')


def stac_root() -> pathlib.Path:
  return data_root() / 'catalog'


def examples_root() -> pathlib.Path:
  # First try for a local path for bazel.
  path = pathlib.Path('examples')
  if path.is_dir(): return path

  # blaze has Fileset support
  return data_root() / 'examples/javascript_examples'


def previews_root() -> pathlib.Path:
  # First try for a local path for bazel.
  path = pathlib.Path('examples')
  if path.is_dir(): return path

  # blaze has Fileset support
  return data_root() / 'examples/javascript_previews'


@dataclasses.dataclass(frozen=True)
class ExamplePaths:
  """Expected normalized relative JS example paths for a STAC Collection.

  All fields are POSIX relative paths under `examples/` of the form
  `<subdir>/<id_with_underscores><suffix>`, lowercased when
  `should_allow_case_mismatch` matches a path component (e.g., `OpenET`).

  Attributes:
    example: Main Code Editor example script (`...js`).
    preview: Thumbnail preview script (`..._preview.js`).
    feature_view: FeatureView example script (`..._FeatureView.js`).
  """

  example: str
  preview: str
  feature_view: str


def collection_subdir(dataset_id: str) -> str:
  """Returns the catalog/examples subdirectory name for a dataset id."""
  parts = dataset_id.split('/')
  if dataset_id.startswith('projects/') and len(parts) > 1:
    return parts[1]
  return parts[0]


def normalize_example_path(rel_path: Union[str, pathlib.Path]) -> str:
  """Returns a POSIX relative path, lowercased if case-mismatch is allowed."""
  path = pathlib.Path(rel_path)
  posix_path = path.as_posix()
  if should_allow_case_mismatch(path):
    return posix_path.lower()
  return posix_path


def example_paths_for_id(dataset_id: str) -> ExamplePaths:
  """Returns normalized expected example, preview, and FeatureView paths."""
  subdir = collection_subdir(dataset_id)
  basename = url_id_for_dataset_id(dataset_id)
  return ExamplePaths(
      example=normalize_example_path(pathlib.Path(subdir, basename + '.js')),
      preview=normalize_example_path(
          pathlib.Path(subdir, basename + '_preview.js')
      ),
      feature_view=normalize_example_path(
          pathlib.Path(subdir, basename + '_FeatureView.js')
      ),
  )


def list_example_scripts(root: pathlib.Path) -> list[str]:
  """Returns sorted POSIX relative paths of non-preview .js scripts."""
  if not root.is_dir():
    raise FileNotFoundError(f'Examples directory does not exist: {root}')
  return sorted(
      path.relative_to(root).as_posix()
      for path in root.rglob('*.js')
      if not path.name.endswith('_preview.js')
  )


def list_preview_scripts(root: pathlib.Path) -> list[str]:
  """Returns sorted POSIX relative paths of *_preview.js scripts."""
  if not root.is_dir():
    raise FileNotFoundError(f'Previews directory does not exist: {root}')
  return sorted(
      path.relative_to(root).as_posix()
      for path in root.rglob('*.js')
      if path.name.endswith('_preview.js')
  )


def url_id_for_dataset_id(dataset_id: str) -> str:
  """Converts a dataset id into a string suitable for use in a URL."""
  assert dataset_id
  return dataset_id.replace('/', '_')


@dataclasses.dataclass
class Node:
  """Container for one STAC Catalog or STAC Collection."""
  id: str
  path: pathlib.Path
  type: StacType
  gee_type: GeeType
  stac: dict[str, object]  # The result of json.load


class IssueLevel(*_StrEnum):  # pyrefly: ignore[invalid-inheritance]
  """How serious is an issue."""
  WARNING = 'warning'
  ERROR = 'error'


@dataclasses.dataclass
class Issue:
  """A record of one issue found in a STAC node."""
  id: str
  path: pathlib.Path
  check_name: str
  message: str
  level: IssueLevel = IssueLevel.ERROR

  def __str__(self):
    return (
        f'Issue(\'{self.id}\', \'{str(self.path)}\', \'{self.check_name}\', '
        f'\'{self.message}\', IssueLevel.{self.level})')


class Check:
  """Parent class for all checks."""
  name: str = 'unknown'

  @classmethod
  def new_issue(cls,
                node: Node,
                message: str,
                level: IssueLevel = IssueLevel.ERROR) -> Issue:
    """Creates a new Issue for the given arguments."""

    # Find the relative path to the checker that produced the error.
    relative_path = []
    for component in reversed(cls.__module__.split('.')):
      if component == 'earthengine_catalog':
        break
      relative_path.insert(0, component)
    module = '/'.join(relative_path)
    link = f'{CHECKER_CODE_ROOT}/{module}.py'
    # Changing the checker filename to have extension .jsonnet rather than .json
    return Issue(
        node.id, node.path.with_suffix('.jsonnet'), link, message, level
    )


class NodeCheck(Check):
  """One node check."""

  @classmethod
  def run(cls, node: Node) -> Iterator[Issue]:
    raise NotImplementedError


class TreeCheck(Check):
  """One tree check."""

  @classmethod
  def run(cls, nodes: list[Node]) -> Iterator[Issue]:
    raise NotImplementedError


# TODO(schwehr): Allow a list of regex for the ids.
def load(root: pathlib.Path) -> list[Node]:
  """Returns a list of Nodes."""
  root_len = len(root.parts)
  nodes: list[Node] = []
  for path in root.rglob('*.json'):
    relative_path = pathlib.Path(*path.parts[root_len:])

    stac = json.loads(path.read_text())
    dataset_id = stac.get('id', UNKNOWN_ID + str(relative_path))
    asset_type = stac.get(TYPE)

    gee_type_str = stac.get(GEE_TYPE)
    gee_type: Optional[GeeType]
    try:
      gee_type = GeeType(gee_type_str)
    except ValueError:
      gee_type = GeeType.NONE
    nodes.append(Node(dataset_id, relative_path, asset_type, gee_type, stac))
  return nodes


def is_in_non_commercial(dataset_id: str) -> bool:
  global NON_COMMERCIAL_LIST
  if not NON_COMMERCIAL_LIST:
    non_commerical_file = data_root() / 'non_commercial_datasets.json'
    NON_COMMERCIAL_LIST = json.loads(non_commerical_file.read_text())
  for pattern in NON_COMMERCIAL_LIST:
    if dataset_id.startswith(pattern):
      return True
  return False


def is_in_share_alike(dataset_id: str) -> bool:
  global SHARE_ALIKE_LIST
  if not SHARE_ALIKE_LIST:
    share_alike_file = data_root() / 'share_alike_datasets.json'
    SHARE_ALIKE_LIST = json.loads(share_alike_file.read_text())
  for pattern in SHARE_ALIKE_LIST:
    if dataset_id.startswith(pattern):
      return True
  return False


_CASE_INSENSITIVE_DIRS = frozenset({'openet'})


def should_allow_case_mismatch(value: str | pathlib.Path | None) -> bool:
  """Returns True if the value belongs to a dir with case-insensitive paths."""
  if not value:
    return False
  if isinstance(value, pathlib.Path):
    return any(p.lower() in _CASE_INSENSITIVE_DIRS for p in value.parts)

  val_lower = value.lower()
  return any(d in val_lower for d in _CASE_INSENSITIVE_DIRS)


def equal_paths(p1: pathlib.Path, p2: pathlib.Path) -> bool:
  """Compares two paths, allowing case-insensitivity if either path does."""
  if should_allow_case_mismatch(p1) or should_allow_case_mismatch(p2):
    return p1.as_posix().lower() == p2.as_posix().lower()
  return p1 == p2


def equal_urls(u1: str, u2: str) -> bool:
  """Compares two URLs, allowing case-insensitivity if either URL does."""
  if should_allow_case_mismatch(u1) or should_allow_case_mismatch(u2):
    return u1.lower() == u2.lower()
  return u1 == u2


def equal_strings(s1: str, s2: str) -> bool:
  """Compares two strings, allowing case-insensitivity if either string does."""
  if should_allow_case_mismatch(s1) or should_allow_case_mismatch(s2):
    return s1.lower() == s2.lower()
  return s1 == s2


def is_valid_display_text(
    text: str,
    allowed_punctuation: Collection[str],
    min_length: int = 1,
    max_length: Optional[int] = None,
    require_upper_start: bool = False,
) -> bool:
  """Returns True if text starts with a letter and uses allowed characters.

  Args:
    text: String to validate.
    allowed_punctuation: Permitted characters after the leading letter, in
      addition to letters, numbers, and combining marks.
    min_length: Minimum inclusive length in Unicode code points.
    max_length: Maximum inclusive length in Unicode code points, or None for no
      upper limit.
    require_upper_start: If True, requires the leading character to satisfy
      str.isupper().

  Returns:
    True if text meets the length bounds, begins with an alphabetic character
    (str.isalpha()) respecting require_upper_start, and every remaining
    character satisfies str.isalnum(), has Unicode category 'Mn' (nonspacing
    mark) or 'Mc' (spacing combining mark), or is in allowed_punctuation.
  """
  if not text or len(text) < min_length:
    return False
  if max_length is not None and len(text) > max_length:
    return False
  first = text[0]
  if not first.isalpha():
    return False
  if require_upper_start and not first.isupper():
    return False
  return all(
      ch.isalnum()
      or unicodedata.category(ch) in ('Mn', 'Mc')
      or ch in allowed_punctuation
      for ch in text[1:]
  )
