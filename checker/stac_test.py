"""Tests for stac."""

import pathlib

from absl.testing import parameterized

from absl.testing import absltest
from checker import stac

CATALOG = stac.StacType.CATALOG
COLLECTION = stac.StacType.COLLECTION
IMAGE = stac.GeeType.IMAGE

ID = 'id'
EMPTY_PATH = pathlib.Path('')


class IssueTest(absltest.TestCase):

  def test_str(self):
    issue = stac.Issue('an id', pathlib.Path('a path'), 'a name', 'a message')
    expect = (
        """Issue('an id', 'a path', 'a name', 'a message', IssueLevel.error)""")
    self.assertEqual(expect, str(issue))

  def test_str_warning(self):
    issue = stac.Issue(
        id='a', path=pathlib.Path('b'), check_name='c', message='d',
        level=stac.IssueLevel.WARNING)
    expect = (
        """Issue('a', 'b', 'c', 'd', IssueLevel.warning)""")
    self.assertEqual(expect, str(issue))


class CheckTest(absltest.TestCase):

  def test_new_issue(self):
    dataset_id = 'an id'
    path = pathlib.Path('a/path.json')
    expected_path = pathlib.Path('a/path.jsonnet')
    stac_type = stac.StacType.COLLECTION
    gee_type = stac.GeeType.TABLE
    stac_data = {'field': 'value'}
    node = stac.Node(dataset_id, path, stac_type, gee_type, stac_data)  # pyrefly: ignore[bad-argument-type]

    message = 'a message'
    issue = stac.Check.new_issue(node, message)

    self.assertEqual(dataset_id, issue.id)
    self.assertEqual(expected_path, issue.path)
    self.assertEqual(
        'https://github.com/google/earthengine-catalog/blob/main/checker/stac.py',
        issue.check_name,
    )
    self.assertEqual(message, issue.message)
    self.assertEqual(stac.IssueLevel.ERROR, issue.level)

  def test_new_issue_with_warning(self):
    dataset_id = 'id2'
    path = pathlib.Path('another/path.json')
    stac_type = stac.StacType.COLLECTION
    gee_type = stac.GeeType.TABLE
    stac_data = {'field2': 'value2'}
    node = stac.Node(dataset_id, path, stac_type, gee_type, stac_data)  # pyrefly: ignore[bad-argument-type]

    message = 'a message'
    issue = stac.Check.new_issue(node, message, stac.IssueLevel.WARNING)

    expect = stac.Issue(
        dataset_id,
        pathlib.Path('another/path.jsonnet'),
        'https://github.com/google/earthengine-catalog/blob/main/checker/stac.py',
        message,
        stac.IssueLevel.WARNING,
    )

    self.assertEqual(expect, issue)

  def test_not_implemented(self):
    node = stac.Node(
        ID, EMPTY_PATH, stac.StacType.COLLECTION, stac.GeeType.TABLE, {})

    with self.assertRaises(NotImplementedError):
      stac.NodeCheck.run(node)
    with self.assertRaises(NotImplementedError):
      stac.TreeCheck.run([node])


class LoadTest(absltest.TestCase):

  def test_found_collections(self):
    stac_root = stac.stac_root()
    nodes = stac.load(stac_root)
    self.assertGreater(len(nodes), 200)


class NoncommercialTest(absltest.TestCase):
  def test_is_in_noncommercial_evaluates_prefix(self):
    # 'WRI/SBTN/naturalLands/v1' is in the noncommercial prefix list, so
    # 'WRI/SBTN/naturalLands/v1/2020' should be considered noncommercial.
    full_asset_id = 'WRI/SBTN/naturalLands/v1/2020'
    self.assertTrue(stac.is_in_non_commercial(full_asset_id))


class ShareAlikeTest(absltest.TestCase):

  def test_is_in_share_alike_evaluates_prefix(self):
    # 'projects/malariaatlasproject/assets/EVI_v061' is in the prefix list,
    # so a full asset id with sub-paths should match.
    full_asset_id = 'projects/malariaatlasproject/assets/EVI_v061/1km/Annual'
    self.assertTrue(stac.is_in_share_alike(full_asset_id))

  def test_is_in_share_alike_exact_match(self):
    self.assertTrue(stac.is_in_share_alike('WRI/SBTN/naturalLands/v1/2020'))

  def test_is_in_share_alike_partial_prefix_does_not_match(self):
    # Shorter string that is a prefix of an entry must not match.
    self.assertFalse(
        stac.is_in_share_alike('projects/malariaatlasproject/assets')
    )

  def test_is_in_share_alike_negative(self):
    self.assertFalse(stac.is_in_share_alike('non_existent_dataset'))

  def test_is_in_share_alike_empty_string(self):
    self.assertFalse(stac.is_in_share_alike(''))


class CaseMismatchTest(absltest.TestCase):

  def test_should_allow_case_mismatch_string(self):
    self.assertTrue(stac.should_allow_case_mismatch('openet'))
    self.assertTrue(stac.should_allow_case_mismatch('OpenET'))
    self.assertTrue(
        stac.should_allow_case_mismatch('projects/openet/assets/foo')
    )
    self.assertTrue(stac.should_allow_case_mismatch('OpenET/catalog.json'))
    self.assertFalse(stac.should_allow_case_mismatch('usgs'))
    self.assertFalse(stac.should_allow_case_mismatch(''))
    self.assertFalse(stac.should_allow_case_mismatch(None))

  def test_should_allow_case_mismatch_path(self):
    self.assertTrue(stac.should_allow_case_mismatch(pathlib.Path('openet')))
    self.assertTrue(
        stac.should_allow_case_mismatch(pathlib.Path('OpenET/catalog.json'))
    )
    self.assertFalse(
        stac.should_allow_case_mismatch(pathlib.Path('usgs/catalog.json'))
    )

  def test_equal_paths(self):
    self.assertTrue(
        stac.equal_paths(
            pathlib.Path('OpenET/catalog.json'),
            pathlib.Path('openet/catalog.json'),
        )
    )
    self.assertFalse(
        stac.equal_paths(
            pathlib.Path('USGS/catalog.json'), pathlib.Path('usgs/catalog.json')
        )
    )
    self.assertFalse(
        stac.equal_paths(
            pathlib.Path('OpenET/catalog.json'),
            pathlib.Path('openet/other.json'),
        )
    )

  def test_equal_urls(self):
    self.assertTrue(stac.equal_urls('https://a/OpenET/b', 'https://a/openet/b'))
    self.assertFalse(stac.equal_urls('https://a/USGS/b', 'https://a/usgs/b'))
    self.assertFalse(
        stac.equal_urls('https://a/OpenET/b', 'https://a/openet/c')
    )

  def test_equal_strings(self):
    self.assertTrue(stac.equal_strings('OpenET', 'openet'))
    self.assertFalse(stac.equal_strings('USGS', 'usgs'))
    self.assertFalse(stac.equal_strings('OpenET', 'other'))


class DisplayTextTest(parameterized.TestCase):

  @parameterized.named_parameters(
      dict(testcase_name='ascii', text='WeatherNext 3', punctuation=' '),
      dict(
          testcase_name='utf8_symbols',
          text='Température 0.05° (m²)',
          punctuation=' .()°',
      ),
      dict(
          testcase_name='nfd_combining_mark',
          text='Cafe\u0301',
          punctuation='',
      ),
      dict(
          testcase_name='mc_combining_mark',
          text='हिन्दी',
          punctuation='',
      ),
  )
  def test_valid_display_text(self, text: str, punctuation: str):
    self.assertTrue(stac.is_valid_display_text(text, frozenset(punctuation)))

  @parameterized.named_parameters(
      dict(
          testcase_name='empty',
          text='',
          min_length=1,
          max_length=10,
          require_upper_start=False,
      ),
      dict(
          testcase_name='too_short',
          text='A',
          min_length=2,
          max_length=10,
          require_upper_start=False,
      ),
      dict(
          testcase_name='too_long',
          text='Abcd',
          min_length=1,
          max_length=3,
          require_upper_start=False,
      ),
      dict(
          testcase_name='non_letter_start',
          text='1abc',
          min_length=1,
          max_length=10,
          require_upper_start=False,
      ),
      dict(
          testcase_name='lowercase_unicode_start',
          text='école',
          min_length=1,
          max_length=10,
          require_upper_start=True,
      ),
      dict(
          testcase_name='disallowed_char',
          text='Bad$text',
          min_length=1,
          max_length=10,
          require_upper_start=False,
      ),
  )
  def test_invalid_display_text(
      self,
      text: str,
      min_length: int,
      max_length: int,
      require_upper_start: bool,
  ):
    self.assertFalse(
        stac.is_valid_display_text(
            text,
            frozenset(' '),
            min_length=min_length,
            max_length=max_length,
            require_upper_start=require_upper_start,
        )
    )

  def test_require_upper_start_allows_unicode_uppercase(self):
    self.assertTrue(
        stac.is_valid_display_text(
            'École', frozenset(), require_upper_start=True
        )
    )


class ExampleHelpersTest(parameterized.TestCase):

  def test_collection_subdir(self):
    self.assertEqual('A', stac.collection_subdir('A/B/C'))
    self.assertEqual('G', stac.collection_subdir('projects/G/assets/H'))
    self.assertEqual('FIRMS', stac.collection_subdir('FIRMS'))
    self.assertEqual('projects', stac.collection_subdir('projects'))

  def test_url_id_for_dataset_id(self):
    self.assertEqual('A_B_C', stac.url_id_for_dataset_id('A/B/C'))
    self.assertEqual(
        'projects_G_assets_H',
        stac.url_id_for_dataset_id('projects/G/assets/H'),
    )
    self.assertEqual('FIRMS', stac.url_id_for_dataset_id('FIRMS'))

  @parameterized.named_parameters(
      dict(
          testcase_name='empty',
          dataset_id='',
          expected_subdir='',
          expected_url_id=None,
      ),
      dict(
          testcase_name='single_slash',
          dataset_id='/',
          expected_subdir='',
          expected_url_id='_',
      ),
      dict(
          testcase_name='leading_slash',
          dataset_id='/A/B',
          expected_subdir='',
          expected_url_id='_A_B',
      ),
      dict(
          testcase_name='trailing_slash',
          dataset_id='A/B/',
          expected_subdir='A',
          expected_url_id='A_B_',
      ),
      dict(
          testcase_name='double_slash',
          dataset_id='A//B',
          expected_subdir='A',
          expected_url_id='A__B',
      ),
      dict(
          testcase_name='projects_trailing_slash',
          dataset_id='projects/',
          expected_subdir='',
          expected_url_id='projects_',
      ),
      dict(
          testcase_name='projects_empty_name',
          dataset_id='projects//A',
          expected_subdir='',
          expected_url_id='projects__A',
      ),
      dict(
          testcase_name='dot',
          dataset_id='.',
          expected_subdir='.',
          expected_url_id='.',
      ),
      dict(
          testcase_name='dotdot',
          dataset_id='..',
          expected_subdir='..',
          expected_url_id='..',
      ),
      dict(
          testcase_name='leading_dot',
          dataset_id='./A',
          expected_subdir='.',
          expected_url_id='._A',
      ),
      dict(
          testcase_name='leading_dotdot',
          dataset_id='../A',
          expected_subdir='..',
          expected_url_id='.._A',
      ),
      dict(
          testcase_name='projects_dot',
          dataset_id='projects/./A',
          expected_subdir='.',
          expected_url_id='projects_._A',
      ),
      dict(
          testcase_name='projects_dotdot',
          dataset_id='projects/..',
          expected_subdir='..',
          expected_url_id='projects_..',
      ),
      dict(
          testcase_name='embedded_dotdot',
          dataset_id='A/../B',
          expected_subdir='A',
          expected_url_id='A_.._B',
      ),
      dict(
          testcase_name='backslash',
          dataset_id='A\\B',
          expected_subdir='A\\B',
          expected_url_id='A\\B',
      ),
      dict(
          testcase_name='nul_byte',
          dataset_id='A\x00B',
          expected_subdir='A\x00B',
          expected_url_id='A\x00B',
      ),
  )
  def test_invalid_dataset_id(
      self,
      dataset_id: str,
      expected_subdir: str,
      expected_url_id: str | None,
  ):
    self.assertEqual(expected_subdir, stac.collection_subdir(dataset_id))
    if expected_url_id is None:
      with self.assertRaises(AssertionError):
        stac.url_id_for_dataset_id(dataset_id)
    else:
      self.assertEqual(expected_url_id, stac.url_id_for_dataset_id(dataset_id))

  def test_normalize_example_path(self):
    self.assertEqual(
        'openet/projects_openet_assets_foo.js',
        stac.normalize_example_path('OpenET/projects_openet_assets_Foo.js'),
    )
    self.assertEqual(
        'USGS/USGS_openet_Foo.js',
        stac.normalize_example_path('USGS/USGS_openet_Foo.js'),
    )
    self.assertEqual(
        'A/A_B.js',
        stac.normalize_example_path(pathlib.Path('A', 'A_B.js')),
    )

  def test_example_paths_for_id(self):
    self.assertEqual(
        stac.ExamplePaths(
            example='A/A_B.js',
            preview='A/A_B_preview.js',
            feature_view='A/A_B_FeatureView.js',
        ),
        stac.example_paths_for_id('A/B'),
    )
    self.assertEqual(
        stac.ExamplePaths(
            example='openet/projects_openet_assets_foo.js',
            preview='openet/projects_openet_assets_foo_preview.js',
            feature_view='openet/projects_openet_assets_foo_featureview.js',
        ),
        stac.example_paths_for_id('projects/openet/assets/Foo'),
    )
    self.assertEqual(
        stac.ExamplePaths(
            example='USGS/USGS_openet_Foo.js',
            preview='USGS/USGS_openet_Foo_preview.js',
            feature_view='USGS/USGS_openet_Foo_FeatureView.js',
        ),
        stac.example_paths_for_id('USGS/openet/Foo'),
    )

  def test_list_example_and_preview_scripts(self):
    root = pathlib.Path(self.create_tempdir().full_path)
    (root / 'A').mkdir()
    (root / 'A/A_B.js').write_text('// example\n')
    (root / 'A/A_B_FeatureView.js').write_text('// fv\n')
    (root / 'A/A_B_preview.js').write_text('// preview\n')
    self.assertEqual(
        ['A/A_B.js', 'A/A_B_FeatureView.js'], stac.list_scripts(root)
    )
    self.assertEqual(
        ['A/A_B_preview.js'], stac.list_scripts(root, previews=True)
    )

  def test_list_scripts_missing_root_raises(self):
    missing = pathlib.Path(self.create_tempdir().full_path) / 'does_not_exist'
    with self.assertRaisesRegex(FileNotFoundError, 'Examples.*does_not_exist'):
      stac.list_scripts(missing)
    with self.assertRaisesRegex(FileNotFoundError, 'Previews.*does_not_exist'):
      stac.list_scripts(missing, previews=True)


if __name__ == '__main__':
  absltest.main()
