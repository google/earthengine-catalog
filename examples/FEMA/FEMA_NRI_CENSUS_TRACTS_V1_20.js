var dataset = ee.FeatureCollection('FEMA/NRI/CENSUS_TRACTS/V1_20');

var visParams = {
  min: 0.0,
  max: 100.0,
  palette: ['4d6dbd', '509bc7', 'f0d55d', 'e07069', 'c7445d'],
};

var compositeRisk = ee.Image().float().paint(dataset, 'RISK_SCORE');
var wildfireRisk = ee.Image().float().paint(dataset, 'WFIR_RISKS');

Map.setCenter(-77.5, 36.5, 6);
Map.addLayer(compositeRisk, visParams, 'Composite Risk Score (RISK_SCORE)');
Map.addLayer(
    wildfireRisk, visParams, 'Wildfire Risk Score (WFIR_RISKS)', false);
Map.addLayer(dataset, null, 'FEMA NRI Census Tracts (for Inspector)', false);
