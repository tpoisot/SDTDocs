# SDT documentation overhaul

## TODO

- [ ] CUT FROM THE FIRST MODEL

## Tutorials

### Start here
- [x] Installation and versioning (from the current index, add landing)
- [x] Getting started

### Worked examples
- [ ] Using testing data - split from getting started
- [ ] Predicting probabilities (AdaBoost)
- [ ] Conformal prediction
- [x] Climate novelty and covariaye shift
- [x] Landcover consensus

## Guides

### Get data
- [ ] GBIF API, GBIF downloads, local GBIF files
- [ ] STAC catalogues
- [ ] List raster layers, list polygon information
- [ ] Getting layers now and in the future
- [x] Reading own layers
- [x] Reading own occurrences
- [x] Reading own polygons

### Prepare and manipulate layers
- [ ] Bounding boxes, reading part of a layer
- [x] Arithmetic, statistics
- [ ] Reclassification
- [ ] Coarsening, sliding windows, splitting and tiling
- [x] Projection
- [ ] Multivariate transformations
- [ ] Clustering

### Work with polygons
- [ ] Polygon operations
- [ ] Zonal statistics
- [ ] tessellation
- [ ] Masking layers, masking with polygons

### Prepare occurrence and training data
- [ ] Layers and occurrences
- [ ] Pseudo-absences
- [ ] Spatial thinning
- [ ] Occurrences from layers

### Build and validate models
- [ ] Pipeline
- [ ] Ensembles
- [x] cross-validation
- [x] variable selection
- [ ] hyper-parameters
- [ ] Variograms and spatial cross-validation
- [ ] PR and ROC curves
- [ ] calibration
- [ ] conformal

### Test models
- [ ] Fauxcurrences
- [ ] Virtual species
- [ ] Neutral landscapes

### Interpret models
- [ ] Feature importance, interpretability, counterfactuals
- [ ] Spatial boundaries
- [ ] Shift and rotate

### Visualize
- [ ] Layers, occurrences, polygons, models (all in a single page)
- [ ] graticules
- [ ] bivariate
- [ ] VSUP
- [ ] Phylopic

GAPS: building ensembles.
MAYBE: Maxent (MOVE to another section - split into ref + use in other tutorials)

## Explanations

### Design of the toolkit
- [ ] Ecosystem map: what each package does and why it is split
- [x] Conventions and design decisions
- [ ] The layer data model and how layers, polygons, and occurrences relate

### Concepts
- [ ] What an SDM is, and what it can and cannot say
- [ ] Presence-only data and the role of pseudo-absences
- [ ] Chosing pseudo-absences
- [ ] Spatial autocorrelation, data leakage, and spatial CV
- [ ] Thresholds, calibration, and probabilities
- [ ] Novelty, extrapolation, and covariate shift
- [ ] Uncertainty and conformal prediction
- [ ] Interpretability versus explanation
- [ ] Coordinates, projections, and resolution trade-offs
- [ ] Choosing data sources (rasters + polygons + GCMs)
- [ ] Provenance, licensing, and citation of data

## Reference
- [ ] Datasets and polygon provider pages (existing)
- [x] Building a new transformer
- [x] Building a new classifier
- [ ] Internals (existing but external)
- [ ] Cheat sheets
