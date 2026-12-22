var collection = ee.ImageCollection('NASA/NISAR/L3_SME2')
    .filterDate('2026-07-01', '2026-07-02');
var soilMoisture = collection.select('soilMoisture');

var visParams = {
  min: 0.0,
  max: 0.5,
  palette: [
    'ffffd9', 'edf8b1', 'c7e9b4', '7fcdbb', '41b6c4',
    '1d91c0', '225ea8', '253494', '081d58'
  ]
};

Map.setCenter(-119.3777, 47.4417, 9);
Map.addLayer(soilMoisture, visParams, 'NISAR Soil Moisture V1');
