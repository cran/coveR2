# coveR2 1.2.0

The two-corner (dual) method uses two thresholds for canopy/sky and mixed pixel, no size analysis is performed

# coveR2 1.1.1
`ignore_white =T` in `auto_thresh()`

# coveR2 1.1.0
A two-corner thresholding method is added setting thdmethod = 'dual' following Macfarlane (2011) <https://doi.org/10.1016/j.agrformet.2011.01.019>

# coveR 1.0.0

* Added a `NEWS.md` file to track changes to the package.

The package has been re-structured:

* It uses `terra` instead of `raster`
* a single function `coveR` allows to perform all the processing steps:
  1. importing images
  2. making binary images of gaps and canopy
  3. classifying gaps based on size
  4. applying theoretical formulas relating canopy to gap fraction
* Segmentation uses a function from CRAN's `mgc`package


