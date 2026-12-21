# SDT documentation overhaul

## Tutorials

### Start here
- [x] Installation and versioning
- [x] Getting started

### Worked examples
- [ ] Predicting probabilities (AdaBoost)
- [x] Climate novelty and covariaye shift
- [x] Conformal prediction
- [x] Inventory of biodiversity data alongside a river
- [x] Landcover consensus
- [x] Stacking models

## Guides

### Get data
- [ ] List polygon information
- [ ] List raster layers
- [ ] Reading parts of a layer
- [ ] Getting layers now and in the future
- [x] GBIF API, GBIF downloads, local GBIF files
- [x] Reading own layers
- [x] Reading own occurrences
- [x] Reading own polygons
- [x] STAC catalogues

### Prepare and manipulate layers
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
- [x] Lines and buffering
- [x] Masking with polygons
- [x] Polygon operations
- [x] Tessellation
- [x] Zonal statistics

### Prepare occurrence and training data
- [x] Layers and occurrences
- [x] Occurrences from layers
- [x] Pseudo-absences
- [x] Spatial thinning

### Build and validate models
- [ ] Ensembles
- [ ] Boosting
- [ ] Spatial cross-validation
- [x] Bagging
- [x] Calibration
- [x] Cross-validation
- [x] Hyper-parameters
- [x] Pipeline
- [x] PR and ROC curves
- [x] Spatial prediction
- [x] Variable selection

### Test models
- [x] Fauxcurrences
- [x] Virtual species
- [x] Neutral landscapes
- [x] Shift and rotate

### Interpret models
- [x] Feature importance
- [x] Spatial boundaries
- [x] Variograms
- [x] Conformal
- [x] Counterfactuals
- [x] Interpretability

### Visualize
- [ ] Bivariate
- [ ] VSUP
- [x] Cross-hatching
- [x] Graticules
- [x] Layers, occurrences, polygons, models
- [x] Phylopic

## Explanations

### Design of the toolkit
- [ ] Ecosystem map: what each package does and why it is split
- [x] Conventions and design decisions
- [ ] The layer data model and how layers, polygons, and occurrences relate

### Concepts
- [ ] What an SDM is, and what it can and cannot say
- [ ] Presence-only data, pseudo-absences
- [ ] Choosing pseudo-absences
- [ ] Coordinates, projections, and resolution trade-offs
- [ ] Choosing data sources (rasters + polygons)
- [ ] Choosing the right GCM and scenario + importance of comparing them
- [ ] Provenance, licensing, and citation of data
- [ ] Spatial autocorrelation, data leakage, and spatial CV
- [ ] Importance of learning curves, and why SDMs can easily overfit
- [ ] Thresholds, calibration, and probabilities
- [ ] Novelty and extrapolation
- [ ] Uncertainty and conformal prediction
- [ ] Interpretability versus explanation

## Reference
- [ ] Cheat sheets
- [ ] Raster data pages
- [ ] Polygon data pages
- [ ] Classifiers pages
- [ ] Transformers pages
- [x] Building a new classifier
- [x] Building a new transformer
- [x] Packages library (public + internals)
