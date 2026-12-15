# SDT documentation overhaul

## TODO

- [ ] Port all examples to BIAB for consistency
- [x] Expand the STAC vignette

## Tutorials

### Start here
- [x] Installation and versioning
- [x] Getting started

### Worked examples
- [ ] Using testing data
- [ ] Predicting probabilities (AdaBoost)
- [x] Conformal prediction
- [x] Climate novelty and covariaye shift
- [x] Landcover consensus
- [x] Stacking models

## Guides

### Get data
- [ ] GBIF API, GBIF downloads, local GBIF files
- [ ] Getting layers now and in the future
- [ ] List raster layers
- [ ] List polygon information
- [x] Reading own layers
- [x] Reading own occurrences
- [x] Reading own polygons
- [x] STAC catalogues

### Prepare and manipulate layers
- [ ] Reading parts of a layer
- [x] Arithmetic, statistics
- [x] burnin!
- [x] Clustering
- [x] Coarsening
- [x] Dealing with misaligned layers
- [x] Multivariate transformations
- [x] Nodata
- [x] Projection
- [x] Reclassification
- [x] Sliding windows
- [x] Tiling

### Work with polygons
- [x] Polygon operations
- [x] Zonal statistics
- [x] Tessellation
- [x] Masking with polygons

### Prepare occurrence and training data
- [ ] Layers and occurrences
- [ ] Occurrences from layers
- [x] Pseudo-absences
- [x] Spatial thinning

### Build and validate models
- [ ] Calibration
- [ ] Ensembles
- [ ] Spatial cross-validation
- [x] Bagging
- [x] Cross-validation
- [x] Hyper-parameters
- [x] Pipeline
- [x] PR and ROC curves
- [x] Spatial prediction
- [x] Variable selection

### Test models
- [ ] Fauxcurrences
- [ ] Virtual species
- [x] Neutral landscapes
- [x] Shift and rotate

### Interpret models
- [ ] Feature importance
- [ ] Interpretability
- [ ] Spatial boundaries
- [ ] Variograms
- [x] conformal
- [x] counterfactuals

### Visualize
- [ ] Bivariate
- [ ] Layers, occurrences, polygons, models (all in a single page)
- [ ] Phylopic
- [ ] VSUP
- [x] Graticules

## Explanations

### Design of the toolkit
- [ ] Ecosystem map: what each package does and why it is split
- [x] Conventions and design decisions
- [ ] The layer data model and how layers, polygons, and occurrences relate

### Concepts
- [ ] What an SDM is, and what it can and cannot say
- [ ] Presence-only data, pseudo-absences, incl. chosing pseudo-absences
- [ ] Spatial autocorrelation, data leakage, and spatial CV
- [ ] Thresholds, calibration, and probabilities
- [ ] Novelty and extrapolation
- [ ] Uncertainty and conformal prediction
- [ ] Interpretability versus explanation
- [ ] Coordinates, projections, and resolution trade-offs
- [ ] Choosing data sources (rasters + polygons + GCMs)
- [ ] Provenance, licensing, and citation of data

## Reference
- [ ] Cheat sheets
- [ ] Datasets and polygon provider pages (existing)
- [x] Building a new classifier
- [x] Building a new transformer
- [x] Demo datasets
- [x] Docstrings (by alphabetical order)
- [x] Internals (existing but external)