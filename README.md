# SDT documentation overhaul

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
- [ ] Bounding boxes, reading part of a layer
- [ ] burnin!
- [ ] Clustering
- [ ] Multivariate transformations
- [ ] Reclassification
- [ ] Splitting and tiling
- [ ] Dealing with misaligned layers
- [x] Arithmetic, statistics
- [x] Coarsening
- [x] Nodata
- [x] Projection
- [x] Sliding windows

### Work with polygons
- [x] Polygon operations
- [x] Zonal statistics
- [x] Tessellation
- [x] Masking with polygons

### Prepare occurrence and training data
- [ ] Layers and occurrences
- [x] Pseudo-absences
- [x] Spatial thinning
- [ ] Occurrences from layers
- [ ] Adding extra variables (layer stack prepation / tick-deer use case)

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
- [ ] interpretability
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
- [ ] Cheat sheets
- [ ] Datasets and polygon provider pages (existing)
- [x] Building a new classifier
- [x] Building a new transformer
- [x] Demo datasets
- [x] Docstrings (by alphabetical order)
- [x] Internals (existing but external)