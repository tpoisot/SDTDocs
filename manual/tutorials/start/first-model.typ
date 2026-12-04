#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [Building our first model])
#show: usecase.with(
  related: (
    "layers",
    "SDMLayer"
  ),
)

In this tutorial, we will work on a dataset of observations of the Ring Ouzel (_Turdus torquatus_) in Switzerland. The purpose of the tutorial is to introduce most of the concepts that are important when working with `SpeciesDistributionToolkit`, by conducting an analysis from start to finish.

We are very much going for breadth, not depth; in particular, this tutorial does not cover any of the theory about species distributions or species distribution models.

At many points throughout the tutorial, there will be links to other vignettes in this manual. They are not meant to be read immediately when they are mentionned, but rather consulted later on to get access to more options and choices for the analyses that are presented here.

```julia
using SpeciesDistributionToolkit
using Statistics
using PrettyTables
```

Most of the data types in `SpeciesDistributionToolkit` can be used with `Makie` for plotting. This is true for layers, polygons, and more. These are all documented in the "Manual" section of the documentation, under "Data visualization". To benefit from this integration, we will load the `CairoMakie` backend.

```julia
using CairoMakie
```

Whenever the names of functions in `SpeciesDistributionToolkit` are not distinctive enough, the functions are not exported. In order to simplify the syntax, declaring a const with a shortened name (as we did just before) is a valid solution, and also introduces no performance cost. This will happen in almost all vignettes.

```julia
const SDT = SpeciesDistributionToolkit
```

As in the rest of the manual, the code to produce the figures is hidden at first. This is because figure code is very verbose, and not specific to the package. Feel free to reveal the code for the figure if you want to see exactly how they are produced.

= Getting the data

We start by downloading a polygon that will be used to delineate our area of interest. For this tutorial, this will be the country of Szwitzerland.

```julia
aoi = getpolygon(PolygonData(NaturalEarth, Countries); resolution = 10)["Switzerland"]
```

There are several polygon providers that come built into the package, and they can be accessed via the "Datasets" menu in the navigation bar at the top of your screen. Some of these polyon providers are about administrative boundaries (GADM, Natural Earth, ESRI), but some others are about eco/bioregions.

To ensure that we only load the raster data that are within the range of our problem, we will first calculate the spatial extent of the polygon we just downloaded. The boundingbox function will work on any object that has spatial coordinates (occurrences, models, layers, etc), and return the bounding box in longitude/latitude.

```julia
extent = SDT.boundingbox(aoi)
```

We will now download the entire suite of 19 BIOCLIM data from the CHELSA2 database #cite(<karg17clima>). Before downloading, we will look at the first three layers.

```julia
chelsa_bioclim = RasterData(CHELSA2, BioClim)
layers(chelsa_bioclim)[1:3]
```

We can also get their full-text descriptions:

```julia
[
    layerdescriptions(chelsa_bioclim)[l]
    for l in layers(chelsa_bioclim)[1:3]
]
```

We have enough information to download these layers, and load them in memory. It is important, whenever possible, to give a spatial extent (`boundingbox`) to the function to read layers. This avoids loading pretty voluminous data into memory when it is not strictly needed. Note that many methods can also take a polygon as an argument, in which case the bounding box will be automatically detected.

#calepin.elements.callout(kind: "note", title: [Data are saved locally])[
  Both polygons and raster data are saved locally, which means that the first download takes longer (the layers must be downloaded before they can be used), but subsequent reads are much faster.
]

The `SDMLayer` function is the main constructor for layers (and can also read from STAC catalogues and local files). When given a `RasterProvider`, it will download (or open) the relevant files. Note that we are passing the area of interest (as a polygon) as the second argument, so that the raster will only be returned within the boundingbox of this geometry.

```julia
L = Vector{SDMLayer{Float32}}(chelsa_bioclim, aoi);
```

#calepin.elements.callout(kind: "note", title: [Accessing raster data])[
  For more information about accessing raster data, refer to the vignette. All datasets (and the complete set of keyword options) are also listed in the navigation bar at the top of the screen.
]

When these layers are first downloaded, they will cover the entire extent of the bounding box, as we can see in @fig-heatmap-uncropped.

#calepin.chunk(
  label: "fig-heatmap-uncropped",
  fig-device-format: "png",
  fig-caption: [Uncropped layer, showing the data over the entire bounding box of the polygon we use as the area of interest.],
)[
  ```julia
  f = Figure(; size = (600, 300))
  ax = Axis(f[1, 1]; aspect = DataAspect())
  heatmap!(ax, L[1]; colormap = :Greys)
  hidespines!(ax)
  hidedecorations!(ax)
  current_figure()
  ```
]

We can mask the entire vector of layers with the polygon we use to define our area of interest. This operation will modify the data in place, so we do not create additional objects.

```julia
mask!(L, aoi);
```

We can see the results of this operation in @fig-heatmap-cropped.

#calepin.chunk(
  label: "fig-heatmap-cropped",
  fig-caption: [Same data as in @fig-heatmap-uncropped, but cropped according to the actual polygon.],
  fig-device-format: "png",
)[
  ```julia
  f = Figure(; size = (600, 300))
  ax = Axis(f[1, 1]; aspect = DataAspect())
  heatmap!(ax, L[1]; colormap = :Greys)
  hidespines!(ax)
  hidedecorations!(ax)
  current_figure()
  ```
]

There is also a `trim` function, which will return a copy of the layers that are re-scaled so that they do not have empty rows/columns on either end. This is not required here, but may come in handy when doing more complex masking operations.

#calepin.elements.callout(kind: "note", title: [Masking layers])[
  Many objects can be masked with polygons, and there are additional methods to mask layers as well. Both are documented in their vignettes. Masking a vector of layers is always faster than masking several layers in a row, because the mask is only calculated once and then re-used.
]

We will now grab a dataset from GBIF, which is a list of all observations of _Turdus torquatus_ in Switzerland according to eBird. We will also grab a second dataset to test the model, which is the same species and country but uses iNaturalist data. Finally, we will get a representation of the species through the Phylopic API.

```julia
records = GBIF.download("10.15468/dl.wye52h"; path="./data", force=false)
test_records = GBIF.download("10.15468/dl.m6b3wg"; path="./data", force=false)
ouzel = taxon(first(entity(records)))
```

#calepin.elements.callout(kind: "note", title: [GBIF data])[
  There are additional vignettes about retrieving data from the GBIF API, from GBIF downloads, or from local GBIF archives.
]

Getting the species as its own variable will allow us, among other things, to retrieve a silhouette from the Phylopic database. Note that it may not be the exact species, but Phylopic curates a taxonomy to return the closest matching organism. If your species is not in the Phylopic database, consider drawing the silhouette and contributing!

```julia
silhouette = Phylopic.imagesof(ouzel; items = 1)
```

We can see the result of our data collection work thus far, by plotting the training and testing records on the region of interest, and adding a silhouette of the species alongside this map.

#calepin.chunk(
  label: "fig-distribution-records",
  fig-caption: [Same data as in @fig-heatmap-uncropped, but cropped according to the actual polygon.],
  fig-device-format: "png",
)[
  ```julia
  f = Figure(; size = (600, 300))
  ax = Axis(f[1, 1]; aspect = DataAspect())
  poly!(ax, aoi; color = :grey95)
  scatter!(ax, records; color = :forestgreen, label = "Training")
  scatter!(
      ax,
      test_records;
      color = (:purple, 0.4),
      strokecolor = :purple,
      strokewidth = 1,
      marker = :rect,
      markersize = 9,
      label = "Testing",
  )
  hidedecorations!(ax)
  hidespines!(ax)
  lines!(ax, aoi; color = :grey10)
  axislegend(ax; position = :rt, framevisible = false)
  silhouetteplot!(
      ax,
      extent.left + 0.3,
      extent.top - 0.2,
      silhouette;
      markersize = 70,
      color = :black,
  )
  current_figure()
  ```
]

At this point, we have collected all of the actual data we can, and it is time to generate pseudo-absences in order to have all of the material to train our model.

= Generation of pseudo-absences

We start by preparing a layer with presence data. This operation will ensure that all of the observations that share a raster cell will only be counted once. Note that for now, we will only work on the training records (from eBird).

```julia
presencelayer = mask(first(L), Occurrences(mask(records, aoi)))
```

The next step is to generate a pseudo-absence mask. We will sample according to the square root of the distance away from a known observation, but never sample a pseudo-absence less than 4km away from an observation, and never further away than 30km. This is close, conceptually, to the "bunching the background" approach from #cite(<voll19bunch>, form: "prose").

```julia
background = sqrt.(pseudoabsencemask(DistanceToEvent, presencelayer))
```

Within this layer of possible location of absences, we will sample at random twice as many pseudo-absences cells as we have presence cells in the presence layer:

```julia
bgpoints = backgroundpoints(
    nodata(background, x -> !(sqrt(4.0) <= x <= sqrt(30.0))),
    2sum(presencelayer),
)
```

#calepin.elements.callout(kind: "note", title: [More on pseudo-absences])[
  There is a vignette with all the pseudo-absence generation methods. A lot of them are built into the package, and adding custom ones is not very difficult!
]

We can take a minute to visualize the dataset, as well as the location of presences and pseudo-absences:

#calepin.chunk(
  label: "fig-presence-absence",
  fig-caption: [Same data as in @fig-heatmap-uncropped, but cropped according to the actual polygon.],
  fig-device-format: "png",
)[
  ```julia
  f = Figure(; size = (600, 300))
ax = Axis(f[1, 1]; aspect = DataAspect())
poly!(ax, aoi; color = :grey90, strokecolor = :black, strokewidth = 1)
scatter!(ax, presencelayer; color = :black)
scatter!(ax, bgpoints; color = :red, markersize = 4)
hidedecorations!(ax)
hidespines!(ax)
  current_figure()
  ```
]

We now have enough information to set-up the actual species distribution model!

= Building the model

== Setting up the model

We will use a model with a PCA for variable transformation, and then use logistic regression with all interactions between variables (i.e. both xᵢ² and xᵢxⱼ) to make the actual prediction. Note that we build this model by passing first the data transformation and the classifier, and then the vector of covariates, the layer with the presences, and the layer with the absences.

```julia
model = SDM(PCATransform, Logistic, L, presencelayer, bgpoints)
```

#calepin.elements.callout(kind: "note", title: [More on pseudo-absences])[
  There is a vignette on model training that covers all of the options, as well as the method to generate ensemble and boosted models. It is is strongly advised to read it after this one. Or do you prefer to use Maxent? You can!.
]

We can tweak the hyperparameters of this model. We can check the default values for this classifier:

```julia
hyperparameters(classifier(model))
```

#calepin.elements.callout(kind: "note", title: [Hyper-parameters])[
  There is a vignette on hyper-parameters that covers all of the functions to get and modify the hyper-parameters of a model.
]

We will set different hyper-parameters, to ensure that the learning rate is slower, the regularization is higher, and we do more training epochs:

```julia
hyperparameters!(classifier(model), :η, 1e-4);
hyperparameters!(classifier(model), :λ, 2e-1);
hyperparameters!(classifier(model), :epochs, 10_000);
```

Note that, because we are generating the SDM from a series of layers, it is georeferenced. A georeferenced model can be plotted directly, as well as used to define spatial cross-validation blocks. We can confirm that the model is georeferenced:

```julia
isgeoreferenced(model)
```

Our model is now ready to be trained. Before we train it, we will perform cross-validation and variable selection.

== Selecting variables

In this section, we will use cross-validation to identify the optimal set of variables for the model. The optimal set of variables is defined as the one that gives the best performance on average over the validation sets.

#calepin.elements.callout(kind: "note", title: [More on cross-validation])[
  Both cross-validation and feature selection are covered in their own vignettes.
]

We start by splitting the dataset into training and validation data. We will use k-fold cross-validation using five splits (the default is ten). By default, the splits are always balanced, so that the training and validation data have the same prevalence of presences.

```julia
folds = kfold(model; k = 5)
```

We will perform variable selection by adding variables one at a time, but we will constrain the model to start with BIO1.

```julia
variables!(model, ForwardSelection, folds; included = [1])
```

The call to `variables!` will modify the model in two significant ways: it will select a subset of the variables, and then it will train the model using all the data available for training.

We can check that the model is trained:

```julia
istrained(model)
```

We can also inspect the list of selected variables:

```julia
variables(model)
```

#calepin.elements.callout(kind: "warning", title: [Index of variables])[
  Models can be reset at any time, which means that dropped variables can be re-included. Therefore, the index of a variable in a model never refers to the list of included variables, but to the entire pool of variables that the model had access to when it was created.
]

At this point, we have a trained model, that is (almost) ready to be used.

== Measuring the performance of the model

Now that we have identified the optimal set of variables, it is important to report the expected performance of this model. This is done internally when selecting the variables, but it is always a good idea to report on multiple measures of model performance, as they will indicate what type of predictions the model does well.

```julia
cval, ctrn = crossvalidate(model);
```

This function returns a series of `ConfusionMatrix` vectors, which can be given as arguments to many measures of classifier performance. Different pages in the manual will use different approaches for validation, but the default that is enforced throughout the package is that Matthew's Correlation Coefficient is the best measure of performance. Whenever a function needs to decide on a "best" model, it will likely have a keyword to change this if necessary.

We can look at the first confusion matrix for the first split on the validation data:

```julia
cval[1]
```

This gives the number of true/false positive/negatives for this specific split of the data.

#calepin.elements.callout(kind: "note", title: [PR and ROC curves])[
  If you want to visualize these curves, there is a vignette on how to measure them.
]

The `crossvalidate` method may also take a second argument, which is a split of the dataset according to different criteria. The output of `kfold` we used earlier is one example, and the package offers several more.

To see how the model performs across a variety of measures, we will look at the averaged value of a few of them over the training and validation data.

```julia
#| results: "typst"
ms = [mcc, tpr, fpr, fnr, tnr, ppv, npv]
M = permutedims([
    m(c) for m in ms, c in [cval, ctrn]
]);
M = hcat(["Training", "Validation"], M);
pretty_table(
    M;
    alignment = [:l, :c, :c, :c, :c, :c, :c, :c],
    backend = :typst,
    column_labels = ["Dataset"; uppercase.(string.(ms))],
    formatters = [fmt__printf("%5.3f", [2, 3, 4, 5, 6, 7, 8])],
)
```

This provides us with an estimate of the performance of our model, which will be useful to guide interpretation.

= Testing the model against novel data

Back at the data collection step, we had also downloaded some testing data. We we will use them to make predictions on the environmental conditions associated to these observations. Note that we are indexing a vector of layers by a vector of occurrences, and this will return a matrix.

```julia
Xₜ = L[test_records];
```

This matrix can be passed to the model (and the `predict` function) to generate the presence/absence prediction for this testing data. Note that the `Xₜ` matrix has the instances on the columns, which is more memory efficient and respect the convention of storing instances as vectors.

```julia
yₜ = predict(model, Xₜ);
```

#calepin.elements.callout(kind: "warning", title: [Dimension of input variables])[
  Because the model keeps the variables that are not included, it must be given the full list of variables in order to make a prediction. In this case, even though we have selected variables, we are passing _all 19_ BioClim variables to make the prediction. This allows us to change the list of included variables at any point in the future.
]

We can calculate the accuracy of this prediction (which is appropriate to do here since the testing data are presence-only, so we do not really have class balance issues):

```julia
accuracy(yₜ, ones(Bool, length(yₜ)))
```

#calepin.chunk(
  label: "fig-testing-results",
  fig-caption: [Same data as in @fig-heatmap-uncropped, but cropped according to the actual polygon.],
  fig-device-format: "png",
)[
  ```julia
  f = Figure(; size = (600, 300))
ax = Axis(f[1, 1]; aspect = DataAspect())
poly!(ax, aoi; color = :grey95)
scatter!(ax, test_records[findall(yₜ)]; color = :black, label = "Correct prediction")
scatter!(ax, test_records[findall(!, yₜ)]; color = :red, label = "Error")
hidedecorations!(ax)
hidespines!(ax)
lines!(ax, aoi; color = :grey10)
axislegend(ax; position = :lt, framevisible = false)
  current_figure()
  ```
]

= Interpreting the model

Before moving on to making spatial predictions, it is important to understand what the model is doing to move from a value of the covariates to a prediction. For this, we can realy on functions that perform model explanations.

> Before moving on to making spatial predictions, it is important to understand what the model is doing to move from a value of the covariates to a prediction. For this, we can realy on functions that perform model explanations.

We will estimate the importance of variables through the PartialDependence measure, which captures the variable that, on average across all training data, has the most different effect on prediction when its value is varied.

```julia
vimp = [featureimportance(PartialDependence, model, v) for v in variables(model)]
vimp ./= sum(vimp)
vord = sortperm(vimp; rev = true)
Dict(zip(layers(chelsa_bioclim)[variables(model)], vimp))
```

#calepin.chunk(
  label: "fig-varimp-partialdependence",
  fig-caption: [Same data as in @fig-heatmap-uncropped, but cropped according to the actual polygon.],
  fig-device-format: "png",
)[
  ```julia
  f = Figure()
ax = Axis(f[1, 1]; ylabel = "Relative feature importance")
lines!(ax, 1:length(vimp), vimp[vord]; color = :black, linestyle = :dash)
textlabel!(ax, 1:length(vimp), vimp[vord], layers(chelsa_bioclim)[variables(model)[vord]])
ylims!(ax; low = 0.0)
hidexdecorations!(ax)
xlims!(ax, 0.5, length(variables(model)) + 0.5)
  current_figure()
  ```
]

We will limit our analysis to the two most important variables:

```julia
v1, v2 = variables(model)[vord[1:2]]
```

If we want to get more information about which these two are, we can use the `layerdescriptions` function to get plain-text information:

```julia
varnames = [
    layerdescriptions(chelsa_bioclim)[l]
    for l in layers(chelsa_bioclim)[[v1, v2]]
]
```

To start with, we can look at the partial response of the model to the most important variables (the rugplots for the presences is at the bottom, and the one for the pseudo-absences at the top).

#calepin.chunk(
  label: "fig-partialresponse",
  fig-caption: [Same data as in @fig-heatmap-uncropped, but cropped according to the actual polygon.],
  fig-device-format: "png",
)[
  ```julia
  f = Figure()
ax = Axis(f[1, 1]; xlabel = varnames[1], ylabel = "Model response")
lines!(
    ax,
    explainmodel(PartialResponse, model, v1, 100; threshold = false)...;
    color = :black,
)
vlines!(ax, features(model, v1)[findall(labels(model))]; ymax = 0.025, color = :grey70)
vlines!(ax, features(model, v1)[findall(.!labels(model))]; ymin = 1-0.025, color = :red)
ylims!(ax, 0, 1)
tightlimits!(ax)
  current_figure()
  ```
]

We can also look at the combination of the two most important variables. This is not a statement about their importance as much as it is a statement about the fact that we are limited in the number of dimensions we can examine at once: a single variable is a line, two variables are a surface, and after this it gets complicated.

#calepin.chunk(
  label: "fig-partialresponse-2d",
  fig-caption: [Same data as in @fig-heatmap-uncropped, but cropped according to the actual polygon.],
  fig-device-format: "png",
)[
  ```julia
  f = Figure()
ax = Axis(f[1, 1]; xlabel = varnames[1], ylabel = varnames[2])
hm = heatmap!(ax,
    explainmodel(PartialResponse, model, (v1, v2), 25; threshold = false)...;
    colormap = Reverse(:batlowW), colorrange = (0, 1),
)
Colorbar(f[1, 2], hm; label = "Model response")
  current_figure()
  ```
]

Note that these responses do not provide the full picture of why the model makes a specific prediction. If we are interested in the effect of a variable on a specific prediction, the right tool is to use Shapley values. They link the value of a given variable to a departure from the average prediction.

#calepin.chunk(
  label: "fig-shapley-response",
  fig-caption: [Same data as in @fig-heatmap-uncropped, but cropped according to the actual polygon.],
  fig-device-format: "png",
)[
  ```julia
  f = Figure()
ax = Axis(f[1, 1]; xlabel = varnames[1], ylabel = "Model response")
scatter!(ax, explainmodel(ShapleyMC, model, v1; threshold = false)...; color = :black)
  current_figure()
  ```
]

Shapley values are a little more informative, because they account for the value of all other variables at the point for which we ask for an explanation. For now, this is enough model explanation, and we will move on to making the first spatial prediction.

= Predictions in space