# SDT documentation overhaul

1. Tutorials (learning-oriented, linear, guaranteed to run)

Start here
- Installation and versioning (from the current index, add landing)
- Getting started (existing, but cut considerably)

Worked examples (existing use-cases, check after cuts to Getting started)
- Using testing data - split from getting started
- Predicting probabilities (AdaBoost)
- ~~Climate novelty and covariaye shift~~
- Shift and rotate -> maybe move to a testing section
- Conformal prediction
- ~~Landcover consensus~~

2. How-to guides (task-oriented)

Get data
- GBIF API, GBIF downloads, local GBIF files
- OpenStreetMap, STAC catalogues
- List raster layers, list polygon information
- Getting layers now and in the future

Prepare and manipulate layers
- Bounding boxes, reading part of a layer
- Arithmetic, statistics, reclassification
- Coarsening, sliding windows, splitting and tiling
- Projection
- Multivariate transformations, clustering

Work with polygons
- Masking layers, masking with polygons
- Polygon operations, zonal statistics, tessellation

Prepare occurrence and training data
- Layers and occurrences
- Pseudo-absences, spatial thinning
- Fauxcurrences, virtual species, occurrences from layers
- Neutral landscapes (maybe under a "Simulate and test" subsection)

Build and validate models
- Pipeline, cross-validation, variable selection, hyper-parameters
- Variograms, spatial cross-validation (moved from "Data usage")
- PR and ROC curves, calibration, conformal

Interpret models
- Feature importance, interpretability, counterfactuals
- Spatial boundaries

Visualize
- Layers, occurrences, polygons, models (all in a single page)
- graticules
- bivariate
- VSUP

GAPS: loading your own rasters, exporting layers and predictions (e.g. GeoTIFF), and building ensembles.
- Maxent (MOVE to another section - split into ref + use in other tutorials)

3. Explanation (understanding-oriented), mostly new

Design of the toolkit
- Ecosystem map: what each package does and why it is split
- Conventions and design decisions
- The layer data model and how layers, polygons, and occurrences relate
Interoperability and the v1 compatibility promise (adapted from the current index)

Concepts behind the workflow
- What an SDM is, and what it can and cannot say
- Presence-only data and the role of pseudo-absences
- Chosing pseudo-absences
- Spatial autocorrelation, data leakage, and why spatial CV matters
- Thresholds, calibration, and probabilities
- Novelty, extrapolation, and covariate shift
- Uncertainty and conformal prediction
- Interpretability versus explanation
- Coordinates, projections, and resolution trade-offs
- Choosing data sources
- Comparing CHELSA, WorldClim, EarthEnv, PaleoClim, and Copernicus
- Comparing polygon providers
- Provenance, licensing, and citation of data

4. Reference (information-oriented)
- Datasets and polygon provider pages (existing)
- Internals (existing)
- Suggested: a "which function for which task" cheat sheet, a glossary, a changelog, and an FAQ fed by the Discussions page