"""Tests for visualizations_image."""

from typing import Any

from absl.testing import parameterized

from absl.testing import absltest
from checker import stac
from checker import test_utils
from checker.node import visualizations_image

IMAGE_COLLECTION = stac.GeeType.IMAGE_COLLECTION


class ValidVisualizationsImageTest(test_utils.NodeTest):

  def setUp(self):
    super().setUp()
    self.check = visualizations_image.Check  # pyrefly: ignore[bad-assignment]

  def test_empty(self):
    self.assert_collection({})

  def test_summaries_not_a_dict(self):
    self.assert_collection({'summaries': 'not a dict'})

  def test_no_bands(self):
    self.assert_collection({'summaries': {}})

  def test_bands_not_list(self):
    self.assert_collection({'summaries': {'eo:bands': 'not a list'}})

  def test_band_not_a_dict(self):
    self.assert_collection({'summaries': {'eo:bands': ['not a dict']}})

  def test_band_name_not_str(self):
    self.assert_collection({'summaries': {'eo:bands': [{'name': 123}]}})

  def test_no_visualizations(self):
    self.assert_collection({'summaries': {'eo:bands': [{'name': 'B1'}]}})

  def test_visualizations_not_list(self):
    self.assert_collection({'summaries': {
        'eo:bands': [{'name': 'B1'}], 'gee:visualizations': 234}})

  def test_visualizations_empty_list(self):
    self.assert_collection({'summaries': {
        'eo:bands': [{'name': 'B1'}], 'gee:visualizations': []}})

  def test_visualization_not_dict(self):
    self.assert_collection({'summaries': {
        'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [1, 2]}})

  def test_visualization_empty_dict(self):
    self.assert_collection({'summaries': {
        'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{}]}})

  def test_1_band(self):
    self.assert_collection({'summaries': {
        'eo:bands': [{'name': 'B1'}],
        'gee:visualizations': [{
            'display_name': 'Display name',
            'image_visualization': {'band_vis': {'bands': ['B1']}}}]}})

  def test_3_band(self):
    self.assert_collection({'summaries': {
        'eo:bands': [{'name': 'B1'}, {'name': 'B2'}, {'name': 'B3'}],
        'gee:visualizations': [{
            'display_name': 'Display name',
            'image_visualization': {'band_vis': {
                'bands': ['B2', 'B3', 'B1']}}}]}})

  def test_gamma_gain(self):
    image_visualization = {'band_vis': {
        'gamma': [1.2], 'gain': [600.0], 'bands': ['B3', 'B2', 'B1']}}
    self.assert_collection({'summaries': {
        'eo:bands': [{'name': 'B1'}, {'name': 'B2'}, {'name': 'B3'}],
        'gee:visualizations': [{
            'display_name': 'Display name',
            'image_visualization': image_visualization}]}})

  def test_bias(self):
    self.assert_collection({'summaries': {
        'eo:bands': [{'name': 'B1'}],
        'gee:visualizations': [{
            'display_name': 'Display name',
            'image_visualization': {'band_vis': {
                'bands': ['B1'], 'gain': [0.1], 'bias': [456]}}}]}})

  def test_palette_hex(self):
    self.assert_collection({'summaries': {
        'eo:bands': [{'name': 'B1'}],
        'gee:visualizations': [{
            'display_name': 'Display name',
            'image_visualization': {'band_vis': {
                'bands': ['B1'], 'palette': ['000088', 'FFFFFF']}}}]}})

  def test_palette_color_names(self):
    self.assert_collection({'summaries': {
        'eo:bands': [{'name': 'B1'}],
        'gee:visualizations': [{
            'display_name': 'Display name',
            'image_visualization': {'band_vis': {
                'bands': ['B1'], 'palette': ['darkorchid', 'cadetblue']}}}]}})


class ErrorVisualizationsImageTest(test_utils.NodeTest):

  def setUp(self):
    super().setUp()
    self.check = visualizations_image.Check  # pyrefly: ignore[bad-assignment]

  def test_visualization_missing_image_visualization(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{1: 2}]}},
        'image must have a image_visualization')

  def test_visualization_missing_image_collection_visualization(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{1: 2}]}},
        'image_collection must have a image_visualization',
        gee_type=IMAGE_COLLECTION)

  def test_visualization_missing_folder_visualization(self):
    self.assert_collection(
        {
            'summaries': {
                'eo:bands': [{'name': 'B1'}],
                'gee:visualizations': [{1: 2}],
            }
        },
        'folder must have a image_visualization',
        gee_type=stac.GeeType.FOLDER,
    )

  def test_visualization_image_visualization_not_dict(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': 'not a dict'}]}},
        'image_visualization must be a dict')

  def test_visualization_no_band(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {1: 2}}]}},
        'Missing band_vis in Unknown')

  def test_visualization_band_viz_not_dict(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': 'not a dict'}}]}},
        'Unknown band_vis must be a dict')

  def test_visualization_band_viz_empty_dict(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {}}}]}},
        'Unknown band_vis must have bands')

  def test_visualization_bands_not_list(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {
                    'band_vis': {'bands': 'not a list'}}}]}},
        'Unknown bands must be a list')

  def test_visualization_bands_empty(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': []}}}]}},
        'There must be 1 or 3 bands')

  def test_visualization_bands_2(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': [1, 2]}}}]}},
        'There must be 1 or 3 bands')

  def test_visualization_bands_not_str(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': [1]}}}]}},
        'band not a str')

  def test_visualization_bands_not_in_eo_bands(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B2']}}}]}},
        'band B2 not in eo:bands')

  def test_min_not_list(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'min': 'not a list'}}}]}},
        'bands must be a list')

  def test_min_empty_list(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'min': []}}}]}},
        'min must be length 1')

  def test_min_1_or_3(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}, {'name': 'B2'}],
            'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1', 'B2', 'B2'], 'min': []}}}]}},
        'min must be length 1 or 3')

  def test_min_not_number(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'min': ['not a number']}}}]}},
        'min values must be numbers')

  def test_max_not_list(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'max': 'not a list'}}}]}},
        'bands must be a list')

  def test_max_empty_list(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'max': []}}}]}},
        'max must be length 1')

  def test_max_1_or_3(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}, {'name': 'B2'}],
            'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1', 'B2', 'B2'], 'max': []}}}]}},
        'max must be length 1 or 3')

  def test_max_not_number(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'max': ['not a number']}}}]}},
        'max values must be numbers')

  def test_min_max_different_sizes(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'min': [1], 'max': [2, 3, 4]}}}]}},
        'min and max lists must be the same size')

  def test_min_gt_max(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'min': [2], 'max': [1]}}}]}},
        'min > max: 2 > 1')

  def test_gamma_not_list(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'min': [1], 'gamma': 'not a list'}}}]}},
        'gamma must be a list')

  def test_gamma_empty_list(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'min': [1], 'gamma': []}}}]}},
        'gamma must be length 1')

  def test_gamma_not_a_number(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'min': [1],
                    'gamma': ['not a number']}}}]}},
        'gamma value must be a number')

  def test_gamma_not_one_element(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'min': [1], 'gamma': [1, 2, 3]}}}]}},
        'gamma must be length 1')

  def test_gamma_too_small(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'min': [1], 'gamma': [0.9]}}}]}},
        'gamma must be in the range of [1..5]')

  def test_gamma_too_large(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'min': [1], 'gamma': [5.01]}}}]}},
        'gamma must be in the range of [1..5]')

  def test_gain_not_list(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'min': [1], 'gain': 'not a list'}}}]}},
        'gain must be a list')

  def test_gain_empty_list(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'min': [1], 'gain': []}}}]}},
        'gain must be length 1 or 3')

  def test_gain_length_not_1_or_3(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'min': [1], 'gain': [1, 2]}}}]}},
        'gain must be length 1 or 3')

  def test_gain_length_not_1_for_1_band_vis(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'min': [1], 'gain': [1, 2, 3]}}}]}},
        'gain must be length 1 for 1 band')

  def test_gain_not_number(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'min': [1], 'gain': ['not a number']}}}]}},
        'gain value must be a number')

  def test_gain_too_small(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'min': [1], 'gain': [0]}}}]}},
        'gain must be in the range of [0.0001..1000]',
        gee_type=IMAGE_COLLECTION)

  def test_gain_too_large(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'min': [1], 'gain': [1001]}}}]}},
        'gain must be in the range of [0.0001..1000]',
        gee_type=IMAGE_COLLECTION)

  def test_bias_not_list(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'min': [1], 'bias': 'not a list'}}}]}},
        'bias must be a list')

  def test_bias_empty_list(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'min': [1], 'bias': []}}}]}},
        'bias must be length 1')

  def test_bias_length_not_1(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}, {'name': 'B2'}, {'name': 'B3'}],
            'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1', 'B2', 'B3'],
                    'min': [1, 2, 3],
                    'bias': [4, 5, 6]}}}]}}, 'bias must be length 1')

  def test_bias_not_number(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}], 'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'min': [1], 'bias': ['not a number']}}}]}},
        'bias value must be a number')

  def test_palette_not_1_band(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}, {'name': 'B2'}, {'name': 'B3'}],
            'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1', 'B2', 'B3'],
                    'min': [1, 2, 3],
                    'palette': ['000088', 'ffffff']}}}]}},
        'palette can only have one band')

  def test_palette_too_large(self):
    palette = [f'0000{c:02x}' for c in range(251)]
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}],
            'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'],
                    'min': [1],
                    'palette': palette}}}]}}, 'palette size should be <= 250')

  def test_palette_bad_color(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}],
            'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'],
                    'min': [1],
                    'palette': ['red', 'bogus']}}}]}},
        'color must be a 6 character hex or color name - '
        'found "bogus"',
        gee_type=IMAGE_COLLECTION)

  def test_palette_hex_with_alpha(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}],
            'gee:visualizations': [{
                'display_name': 'Display name',
                'image_visualization': {'band_vis': {
                    'bands': ['B1'], 'palette': ['violet', 'ff000088']}}}]}},
        'color must be a 6 character hex or color name - found "ff000088"')

  def test_palette_color_name_and_hex(self):
    self.assert_collection(
        {'summaries': {
            'eo:bands': [{'name': 'B1'}],
            'gee:visualizations': [{
                'image_visualization': {'band_vis': {
                    'bands': ['B1'],
                    'min': [1],
                    'palette': ['violet', 'aa22ff']}}}]}},
        'colors must be all hex or all color names. Found a mix of both')


class GeeClassesMaxTest(parameterized.TestCase, test_utils.NodeTest):

  def setUp(self):
    super().setUp()
    self.check = visualizations_image.Check  # pyrefly: ignore[bad-assignment]

  @parameterized.named_parameters(
      dict(
          testcase_name='max_equals_max_class',
          classes=[{'value': 1}, {'value': 5}, {'value': 10}],
          band_vis={'bands': ['B1'], 'min': [1], 'max': [10]},
          dataset_id='a/collection',
      ),
      dict(
          testcase_name='max_exceeds_max_class',
          classes=[{'value': 1}, {'value': 5}, {'value': 10}],
          band_vis={'bands': ['B1'], 'min': [1], 'max': [12]},
          dataset_id='a/collection',
      ),
      dict(
          testcase_name='no_max_set',
          classes=[{'value': 1}, {'value': 5}, {'value': 10}],
          band_vis={'bands': ['B1']},
          dataset_id='a/collection',
      ),
      dict(
          testcase_name='three_band_vis',
          classes=[{'value': 1}, {'value': 5}, {'value': 10}],
          band_vis={'bands': ['B1', 'B1', 'B1'], 'min': [1], 'max': [5]},
          dataset_id='a/collection',
      ),
      dict(
          testcase_name='allowlisted_exception',
          classes=[{'value': 0}, {'value': 3}, {'value': 251}],
          band_vis={'bands': ['B1'], 'min': [0], 'max': [3]},
          dataset_id='OPERA/DSWX/L3_V1/S1',
      ),
  )
  def test_valid_max_for_gee_classes(
      self,
      classes: list[dict[str, Any]],
      band_vis: dict[str, Any],
      dataset_id: str,
  ):
    self.assert_collection(
        {
            'summaries': {
                'eo:bands': [{'name': 'B1', 'gee:classes': classes}],
                'gee:visualizations': [{
                    'display_name': 'Display name',
                    'image_visualization': {'band_vis': band_vis},
                }],
            }
        },
        dataset_id=dataset_id,
    )

  @parameterized.named_parameters(
      dict(
          testcase_name='clamps_highest_class',
          classes=[{'value': 1}, {'value': 5}, {'value': 10}],
          max_val=5,
          expected=(
              'band_vis max (5) for band "B1" is less than the highest'
              ' gee:classes value (10), which clamps higher class values in'
              ' visualization; set max to at least 10'
          ),
      ),
      dict(
          testcase_name='clamps_float_max',
          classes=[{'value': 0}, {'value': 1}, {'value': 2}],
          max_val=1.5,
          expected=(
              'band_vis max (1.5) for band "B1" is less than the highest'
              ' gee:classes value (2), which clamps higher class values in'
              ' visualization; set max to at least 2'
          ),
      ),
  )
  def test_max_below_max_gee_class_fails(
      self,
      classes: list[dict[str, Any]],
      max_val: int | float,
      expected: str,
  ):
    self.assert_collection(
        {
            'summaries': {
                'eo:bands': [{'name': 'B1', 'gee:classes': classes}],
                'gee:visualizations': [{
                    'display_name': 'Display name',
                    'image_visualization': {
                        'band_vis': {
                            'bands': ['B1'],
                            'min': [0],
                            'max': [max_val],
                        }
                    },
                }],
            }
        },
        expected,
    )

  @parameterized.named_parameters(
      dict(
          testcase_name='non_str_band',
          bands=[[]],
          expected='band not a str',
      ),
      dict(
          testcase_name='unknown_band',
          bands=['B2'],
          expected='band B2 not in eo:bands',
      ),
  )
  def test_invalid_band_with_max_skips_class_check(
      self,
      bands: list[Any],
      expected: str,
  ):
    self.assert_collection(
        {
            'summaries': {
                'eo:bands': [{'name': 'B1', 'gee:classes': [{'value': 10}]}],
                'gee:visualizations': [{
                    'display_name': 'Display name',
                    'image_visualization': {
                        'band_vis': {'bands': bands, 'min': [0], 'max': [5]}
                    },
                }],
            }
        },
        expected,
    )


if __name__ == '__main__':
  absltest.main()
