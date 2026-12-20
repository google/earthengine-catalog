var start = '1998-01-01';
var end = '1999-01-01';
var dataset = ee.ImageCollection('projects/openet/assets/ensemble/conus/gridmet/monthly/v2_0_pre2000')
  .filterDate(start, end);

// Mosaic MGRS tiles per distinct month to avoid double-counting narrow UTM
// zone-seam overlaps, then sum only pixels valid in every month of the window.
// Masked months (typically winter cloud/snow gaps) otherwise sum as zero; fill
// missing months or narrow to the growing season rather than dropping
// incomplete regions (which can bias comparisons).
var expectedMonths = ee.Date(end).difference(ee.Date(start), 'month').round();
var months = dataset.aggregate_array('system:time_start').distinct();
var monthly = ee.ImageCollection(
  months.map(function(t) {
    return dataset.filter(ee.Filter.eq('system:time_start', t))
      .select('et_ensemble_mad')
      .mosaic();
  })
);
var et = monthly.sum().updateMask(monthly.count().eq(expectedMonths));

var visualization = {
  min: 0,
  max: 1400,
  palette: [
    '9e6212', 'ac7d1d', 'ba9829', 'c8b434', 'd6cf40', 'bed44b', '9fcb51',
    '80c256', '61b95c', '42b062', '45b677', '49bc8d', '4dc2a2', '51c8b8',
    '55cece', '4db4ba', '459aa7', '3d8094', '356681', '2d4c6e',
  ]
};

Map.setCenter(-100, 38, 5);

Map.addLayer(et, visualization, 'OpenET Ensemble Annual ET');
