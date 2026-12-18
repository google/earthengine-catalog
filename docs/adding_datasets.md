These instructions outline the workflow of adding a new dataset
to the Earth Engine catalog. See [docs on making simple edits](simple_edits.md)
for pointers on creating pull requests in GitHub.

## Overview

[Publisher catalogs](https://developers.google.com/earth-engine/datasets/publisher) should be used whenever possible.

To add a new dataset:

* File a request and get confirmation that the dataset will be accepted.
* Write a jsonnet file describing the dataset. Write example JS scripts.
* Create and submit a GitHub pull request with these files.

See also
[dataset acceptance criteria](https://developers.google.com/earth-engine/publisher_data_catalogs_eligibility).

## Timelines

Large-scale data uploads and writing good dataset descriptions can be
complicated, so please follow these timing rules if you have a dataset
launch deadline:

* 4 weeks before the launch: notify the Earth Engine Data team
  about the upcoming dataset
* 2 weeks before the launch: upload test data to Earth Engine
  and send them for a review
* 1 week before the launch: create a pull request for the dataset
  description and send it for review

## Detailed steps for adding a new dataset:

Note: For large vector datasets, it may be preferable to ingest them into BigQuery. See [Guide: Ingesting Geospatial Vector Datasets into BigQuery](guide_to_ingest_geospatial_data_into_bigquery.md) for detailed instructions.

1. File a bug
[to add a new dataset](https://issuetracker.google.com/issues?q=status:(open%20%7C%20new%20%7C%20assigned%20%7C%20accepted)%20componentid:1161680&p=1)
or
[to update an existing one](https://issuetracker.google.com/issues?q=status:(open%20%7C%20new%20%7C%20assigned%20%7C%20accepted)%20componentid:1161653).
Reference the existing user-uploaded asset id and make sure the asset is
publicly readable.

1. Get a general confirmation from the Earth Engine Data team that the dataset
will be accepted.

1. Create a jsonnet file describing the dataset using any of the existing files
as a starting point. See [template files with field annotations](../catalog/TEMPLATE)
and the [documentation index](../AGENTS.md). The order of the fields that are
located at the same level does not matter.

1. Add `ee.link.license()` in `links` pointing to the licensing terms URL and
follow [Licensing and Terms of Use](data_and_licensing.md#licensing-and-terms-of-use).

1. New dataset will not be activated at first. To indicate that, set
`'gee:status': 'beta'` at the top level.

1. Add a pointer to the new file to the `catalog.jsonnet` file in the same
directory.

1. In the examples/ directory, create a JavaScript file that will be used as
the main example.

1. In the same directory, create another JavaScript file that generates a
256x256 preview thumbnail. This thumbnail will be used in the catalog to
identify the dataset, so choose a representative and good-looking
visualization. Make sure to hide the basemap (e.g., by using a single-color
background). If your dataset has transparent nodata areas, blend a solid
gray background under it in your preview script using the following pattern:

   ```javascript
   var gray = 150;
   var background = ee.Image.rgb(gray, gray, gray).visualize({min: 0, max: 255});
   var visualizedImage = yourRawImage.visualize(yourVisParams);
   var imageWithBackground = ee.ImageCollection([background, visualizedImage]).mosaic();

   print(ui.Thumbnail({image: imageWithBackground, params: imageParams}));
   ```

1. Create a GitHub pull request with all the files you changed or added.

1. This will trigger automatic syntax and validity checks. Their results can be
seen in the "Checks" section of the pull request UI. Fix as many issues as you
can, and ask the Earth Engine Data team for help with the rest.

1. When all the checks pass, ask the Earth Engine Data team to review the PR.

1. When the PR is approved, submit it. Wait for the Earth Engine Data team to
activate the dataset (this usually simply means adding the thumbnails generated
by the preview script).

1. Review the dataset page in the [HTML catalog](https://developers.google.com/earth-engine/datasets) to make sure everything looks good.

## Data normalization

See [Data Normalization](data_and_licensing.md#data-normalization).

## Common errors.

1. If you are getting the error "text block not terminated with |||”.",the
problem is with indentation. You can temporarily fix it by switching,
e.g.,

```
description: |||
 Badly
indented
         text
|||
```
to

```
description: |||
  one good line
|||,
```
and then gradually reintroducing the real lines. Make sure to strip
trailing whitespaces on empty lines and watch out for tab characters.

