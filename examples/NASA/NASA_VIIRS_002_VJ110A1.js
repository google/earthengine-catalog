var dataset = ee.ImageCollection('NASA/VIIRS/002/VJ110A1')
                  .filter(ee.Filter.date('2025-04-01', '2025-05-01'));
var snowCover = dataset.select('NDSI_Snow_Cover');
var snowCoverVis = {
  min: 0.0,
  max: 100.0,
  palette: ['000000', '0dffff', '0524ff', 'ffffff'],
};
Map.setCenter(82, 30, 4);
Map.addLayer(snowCover, snowCoverVis, 'Snow Cover');
