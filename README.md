# SDT documentation overhaul

## Tutorials

### Start here
- [x] Installation and versioning
- [x] Getting started

### Worked examples
- [ ] Using testing data
- [ ] Predicting probabilities (AdaBoost)
- [ ] Conformal prediction
- [x] Climate novelty and covariaye shift
- [x] Landcover consensus

## Guides

### Get data
- [ ] GBIF API, GBIF downloads, local GBIF files
- [x] STAC catalogues
- [ ] List raster layers, list polygon information
- [ ] Getting layers now and in the future
- [x] Reading own layers
- [x] Reading own occurrences
- [x] Reading own polygons

### Prepare and manipulate layers
- [ ] Bounding boxes, reading part of a layer
- [x] Arithmetic, statistics
- [ ] Reclassification
- [x] Coarsening
- [x] Sliding windows
- [ ] splitting and tiling
- [ ] Masking and nodata
- [x] Projection
- [ ] Multivariate transformations
- [ ] Clustering

### Work with polygons
- [x] Polygon operations
- [x] Zonal statistics
- [x] Tessellation
- [x] Masking with polygons

### Prepare occurrence and training data
- [ ] Layers and occurrences
- [ ] Pseudo-absences
- [x] Spatial thinning
- [ ] Occurrences from layers
- [ ] Adding extra variables (layer stack prepation / tick-deer use case)

### Build and validate models
- [ ] Pipeline
- [ ] Ensembles
- [x] cross-validation
- [x] variable selection
- [x] hyper-parameters
- [ ] spatial cross-validation
- [x] PR and ROC curves
- [ ] calibration
- [ ] spatial prediction

### Test models
- [ ] Fauxcurrences
- [ ] Virtual species
- [ ] Neutral landscapes
- [ ] Shift and rotate **do this one next**

### Interpret models
- [ ] Feature importance
- [x] conformal
- [ ] interpretability
- [x] counterfactuals
- [ ] Variograms
- [ ] Spatial boundaries

### Visualize
- [ ] Layers, occurrences, polygons, models (all in a single page)
- [ ] graticules **do this one next**
- [ ] bivariate
- [ ] VSUP
- [ ] Phylopic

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
- [ ] Demo datasets
- [ ] Docstrings (by alphabetical order)