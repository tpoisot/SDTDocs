#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Building our first model])
#show: usecase

Welcome! In the first tutorial, we will work on a dataset of observations of the lobster mushroom, _Hypomyces lactifluorum_, in the country of Mexico.

The purpose of this dataset is to illustrate the key steps in an analysis, and introduce some elements of how the package is organized. By the end of this tutorial, we will have retrieved occurrences, raster, and polygon data; generated pseudo-absences; defined, improved, and trained a species distribution model; understood the impact of the most important feature; extrapolated this model under climate change; concluded on the future range of this species; finally, measured the amout of range change across different eco-regions.

Each of these steps (and everything else not covered by this introduction) are documented in the _Guides_ section of the manual, and in some of the worked-out examples from the _Tutorials_ section as well. We are going for bradth over depth in this page!

= Setting up the environment

The first step in every analysis will be to load the package from the project where we work (see the page on #link("/manual/tutorials/start/installation.html")[Installation] for a refresher).

```julia
#| eval: false
using SpeciesDistributionToolkit
```

Because some methods are not exported, and because the package has a long name, we will define a shortcut. This will make our code a little more compact when needed.

```julia
#| eval: false
const SDT = SpeciesDistributionToolkit
```

This is not a required step, and we can safely ignore it if the code we are writing is not relying on unexported methods.

The next step is to load a #link("https://makie.org/website/")[Makie] backend, as this is what we use for data visualization. `CairoMakie` works extremely well to produce static figures.

```julia
#| eval: false
using CairoMakie
```

Intercting with future climate data requires to specify some time intervals, and we will import thet `Dates` standard library.

```julia
import Dates
```

Finally, as the analysis involves some random aspect (notably for model cross-validation), we will set a seed for our random number generator, in order to keep results reproducible.

```julia
import Random
Random.seed!(1312)
```

Throughout this manual, we will assume that the environment is started with the following lines:

```julia
#| eval: false
import Random; Random.seed!(1312)
using SpeciesDistributionToolkit
const SDT = SpeciesDistributionToolkit
using CairoMakie
```

Therefore, they will be omitted from the other vignettes, for the sake of brevity.

This concludes the setup of our environment, and we can now start the actual analysis.

= Defining the study area

The first step is to establish our study area. This will be important in order to ensure that we are only making predictions where appropriate, and also to only load the data that we need for the analysis. Here, we want to retrieve the country of Mexico:

```julia
mx = getpolygon(PolygonData(NaturalEarth, Countries))["Mexico"]
```

In order to make the map, we will also draw the coastline surrounding our study area. As we are interested in a species that does not live in lakes, we will also grab a dataset of large lakes, to remove them from our data.

We start by picking a boundingbox that is slightly larger than our study area:

```julia
extent = SDT.boundingbox(mx, padding=2.0)
```

The next step is to clip the datasets for coastlines and lakes, in order to only keep the relevant part.

```julia
lakes = clip(getpolygon(PolygonData(NaturalEarth, Lakes)), extent)
land = clip(getpolygon(PolygonData(NaturalEarth, Land)), extent)
```

As we seek to exclude the lakes area from the landmass, we can simply use the substraction operator:

```julia
boundaries = land - lakes
```

Finally, we will make sure that the lakes are also removed from the country surface.

```julia
mx = intersect(mx, boundaries)
```

At this stage, we have all the polygon data we need in order to carry out our analysis.

= Preparing occurrence data

We start by retrieving a DOI from GBIF. We could use the DOI directly in the download function, which we will introduce in a minute, but looking up all the metadata is quite important.

```julia
dataset_info = GBIF.doi("10.15468/dl.tpnqhh")
```

In order to turn this dataset into a useful source of occurrence data, we will apply several steps. First, we will download it. Second, we will remove all occurrences that are not in the country we are making the prediction in. Finally, we will apply light spatial thinning, to ensure that no points are closer than 20 km. This can be expressed as a series of chained operations:

```julia
records = GBIF.download(dataset_info["key"]) |>
  r -> mask(r, mx) |>
  Occurrences |>
  r -> thin(r, 20.) |>
  Occurrences
length(records)
```

Note that we are re-expressing the set of occurrences as an `Occurrences` object, which is required currently but will eventually be handled automatically by future versions of the package.

At this point, we have our occurrences data in hands, and are ready to start the modeling steps proper.

= Preparing raster data

Before we jump into modeling, we will collect information about the environment for our study area. We start by defining a raster data provider, here the CHELSA v. 2 BioClim variables #cite(<karg17clima>). Throughout this tutorial, we use the pre-packages datasets from the `SimpleSDMDatasets` component package, but `SDT` supports interacting with STAC catalogues, which is usually the right way to get access to a lot more data.

```julia
rasterdata = RasterData(CHELSA2, BioClim)
```

Retrieving all of the layers is simple, and we also specify the spatial resolution, in minutes of arc. As the layers, when clipped, may have small mis-alignments in the boundingboxes, we will also reconcile them (there is a vignette on dealing with misaligned layers).

```julia
climate = Vector{SDMLayer{Float32}}(rasterdata, mx)
mask!(climate, mx)
reconcile!(climate)
```

Note that we call the `mask!` function to ensure that all pixels that are not within our study area are turned off.

= Generating pseudo-asbences

The data we retrieved from GBIF are presence only data, so we will generate a series of pseudo-absences to go with them.

First, we will apply a more relevant form of spatial thinning, by considering that all occurrences within a grid cell in the raster data only count for one observation:

```julia
presencelayer = mask(first(climate), records)
```

To generate pseudo-absences, we will borrow from the idea of #cite(<voll19bunch>, form: "prose"), and pick locations that are further away from known occurrences, but within a certain radius. The rule we end up with is that pseudo-absences are between 25 and 400km from known occurrences, and we additionally taper the effect of the distance to keep their distributio homogeneous.

```julia
absencemask = pseudoabsencemask(DistanceToEvent, presencelayer)
absencelayer = backgroundpoints(
  nodata(absencemask, x -> (x <= 25)|(x >= 400)).^0.8,
  2sum(presencelayer)
)
```

We generate two pseudo-absence cells for every cell with at least one documented presence, which will give us a moderate class imbalance, but enough data that our model will be able to make some robust predictions.

= Defining the model

The model we will explore for this tutorial is a very simple one: no data transformation, followed by a neural network (a multi-layer perceptron).

```julia
model = SDM(RawData, NeuralNetwork, climate, presencelayer, absencelayer)
```

Neural networks have a lot of hyper-parameters to change, and we will spend more time on this during the next section. For now, we are only looking at some core properties of the model itself.

Models can be defined in a variety of ways, including spatial/non-spatial data, as documented elsewhere in this manual. For now, we will simply check that the model has spatial information:

```julia
isgeoreferenced(model)
```

We further check that it is not trained yet:

```julia
istrained(model)
```

And that we have collected all 19 variables:

```julia
variables(model)
```

When a model has georefenced information, we can plot it directly. This is very useful to inspect where the occurrences and pseudo-absences are located:

#calepin.chunk(
  label: "fig-first-model-scatter",
  fig-caption: [Spatial distribution of model training instances for _Hypomyces lactifluorum_ (lobster mushroom) in Mexico.],
  fig-alt-text: "Map of Mexico showing model training instances",
  fig-device-format: "png",
)[
  ```julia
  f = Figure()
  ax = Axis(f[1,1])
  poly!(ax, boundaries, color=:grey98)
  poly!(ax, mx, color=:grey95)
  scatter!(ax, absences(model), color=:black, markersize=5, marker=:rect, label="Pseudo-absences")
  scatter!(ax, presences(model), color=:orange, markersize=8, label="Observations")
  lines!(ax, mx, linestyle=:dash, color=:black)
  lines!(ax, boundaries, color=:grey20)
  tightlimits!(ax)
  axislegend(ax; position=:lb)
  current_figure()
  ```
]

If we are unhappy with the pseudo-absences, we can change them, or keep going.

= Training the model

Before training the model, it is generally advisable to inspect the hyper-parameters that we can tweak in order to make the model better:

```julia
hyperparameters(classifier(model))
```

The `NeuralNetwork` classifier has more hyper-parameters than many others, and they are all documented in the _Reference_ section. For now, we will change the size and number of hidden layers, and decrease the learning rate a little:

```julia
hyperparameters!(classifier(model), :hidden_layers, [16, 18, 12, 8])
hyperparameters!(classifier(model), :η, 0.001)
```

We will add a little bit of weight decay, and a 5% dropout rate, which should also contribute to preventing overfitting:

```julia
hyperparameters!(classifier(model), :weight_decay, 0.005)
hyperparameters!(classifier(model), :dropout, 0.05)
```

All of this is expected to result in a model that is longer to train, but ideally would generalize better.

At this time, it is a good idea to run some cross-validation, as this will give us a clue of what the performance would be without any effort. The default approach is 10-folds cross-validation with a stratification ensuring that all folds keep the same class balance.

Cross-validation will return confusion matrices for the training and validation sets. For example, we can look at the confusion matrix for the first validation fold:

```julia
folds = kfold(model)
Cv0,Ct0 = crossvalidate(model, folds)
Cv0[1]
```

Confusion matrices keep track of the false positives, false negatives, true positives, and true negatives. Without going into the details of cross-validation too much, we will report the average performance for the validation folds:

```julia
_p = round(mcc(Cv0); digits=2)
_c = round(ci(Cv0, mcc); digits=3)
println("MCC (validation) ≈ $(_p) ± $(_c)")
```

Of course, it is important to also check the same information for the training data:

```julia
_p = round(mcc(Ct0); digits=2)
_c = round(ci(Ct0, mcc); digits=3)
println("MCC (training) ≈ $(_p) ± $(_c)")
```

This is great: these two values are high enough, and the validation dataset is not worse than the training dataset. We will attempt to improve this by applying a round of forward variable selection:

```julia
variables!(model, ForwardSelection)
```

We can check that the model has selected a reduced set of variables:

```julia
variables(model)
```

It is important to note that variable selection will also take care of training the model, so it is directly usable. We can confirm this:

```julia
istrained(model)
```

If the model is not trained, don't worry - the `predict` function will not work, and there will be an error message indicating that the model is not ready to predict, as it is untrained.

Ideally, we would like the model performance to have improved a little (or a lot!) after variable selection, which we will check with more cross-validation:

```julia
Cv1,Ct1 = crossvalidate(model, folds)
_p = round(mcc(Cv1); digits=2)
_c = round(ci(Cv1, mcc); digits=3)
println("MCC (validation) ≈ $(_p) ± $(_c)")
```

This does not seem to be the case. We may want to experiment with other variable selection techniques, or simply restore the model to using all the available variables:

```julia
variables!(AllVariables, model)
train!(model)
```

As all the raster data providers have documented metadata, we can inspect the variables that have been selected by the model:

```julia
featurenames = [
    layerdescriptions(rasterdata)[v]
    for v in layers(rasterdata)[variables(model)]
]
```

= A digression on overfitting

We can take a minute to check that our neural network did not significantly overfit. For this, we will turn the recording of loss history on. Not all classifiers offer this functionality.

```julia
hyperparameters!(classifier(model), :record, true)
```

We will now re-start the training, with a holdout validation dataset:

```julia
trn,val = holdout(model; proportion=0.1)
train!(model; training=trn)
```

We can now check the outcome:

```julia
#| label: "fig-first-model-overfitting"
#| fig-device-format: "png"
#| fig-caption: "Learning curve for the model with a neural network. In real life, this might call for a slightly lower learning rate."
f = Figure()
ax = Axis(f[1,1]; xlabel="Epoch", ylabel="Loss")
lines!(ax, classifier(model).history.training, color=:black, label="Training")
scatter!(ax, classifier(model).history.validation, color=:red, label="Validation")
axislegend(ax; position=:rt)
current_figure()
```

Note that the early stopping mechanism worked! When the loss on the validation data started getting worse, the algorithm terminated. We can compare the number of epochs in the figure to the maximum number of epochs we allowed throug the hyper-parameters:

```julia
hyperparameters(classifier(model), :epochs)
```

We will re-train the model with the full training dataset, but with history recording turned off in order to save space.

```julia
hyperparameters!(classifier(model), :record, false)
train!(model)
```

= Understanding the effect of variables

With a trained model, we can think about feature importance, in order to examine the effect of the most important one. We will use a measure of importance based on partial dependence #cite(<gree18simpl>), and identify the index of the most important variable.

```julia
feature_imp = [
    featureimportance(PartialDependence, model, v; threshold=false)
    for v in variables(model)
]
mimp = last(findmax(feature_imp))
```

Note that we use the `threshold=false` argument, to indicate that we care about the importance of the variable on the model score, and not on the binary classification outcome. If we care about the binary classification outcome, using `threshold=true` (or omitting it entirely) will work.

We can generate an explanation of the effect of this variable on the model, in order to generate the partial dependence plot.

#calepin.chunk(
  label: "fig-first-model-explanation",
  fig-caption: [Partial dependence plot showing the marginal effect of the most influential environmental variable on model predictions. This visualization demonstrates how the model scores changes across the range of this variable. The full PDP is presented, as well as the ones for the observations and pseudo-absences only.],
  fig-alt-text: "Line plot showing how the model's prediction varies with the most important environmental variable",
  fig-device-format: "png",
)[
  ```julia
  f = Figure()
  ax = Axis(f[1,1], xlabel=featurenames[mimp], ylabel = "Partial dependence")
  lines!(ax, explainmodel(PartialDependence, model, variables(model)[mimp]; threshold=false)..., color=:black, label="All instances")
  lines!(ax, explainmodel(PartialDependence, model, variables(model)[mimp]; instances=findall(labels(model)), threshold=false)..., color=:orange, label="Observations", linewidth=2)
  lines!(ax, explainmodel(PartialDependence, model, variables(model)[mimp]; instances=findall(!, labels(model)), threshold=false)..., color=:black, linestyle=:dash, label="Pseudo-absences")
  ylims!(ax, (0, 1))
  tightlimits!(ax)
  axislegend(ax; position=:rt)
  current_figure()
  ```
]

At this point, we have ensured that our model is performant, and looked at what variables are driving the predictions, and thus we know enough to start inspecting the predicted species range.

= Inspecting the prediction

The predicted range can be obtained with the `predict` function, which requires a model to work, but will generate a spatial prediction when it is applied to a series of layers:

```julia
predict(model, climate)
```

Without a `threshold` keyword, this will return the predicted range, but we can use `threshold=false` to get the model score. Because the output of this is a layer, we can plot it directly, in order to get the predicted distribution.

#calepin.chunk(
  label: "fig-first-model-spatial-prediction",
  fig-caption: [Predicted species distribution for _Hypomyces lactifluorum_ in Mexico based on the trained neural network with selected environmental variables. Warmer colors indicate higher predicted suitability for species presence, while cooler colors indicate lower suitability. The species' known range is concentrated in central and southern Mexico, with high suitability in mountainous regions.],
  fig-alt-text: "Heat map of Mexico showing model predictions with color gradient from low to high probability of species presence",
  fig-device-format: "png",
)[
  ```julia
  f = Figure()
  ax = Axis(f[1,1])
  poly!(ax, boundaries, color=:grey90)
  hm = heatmap!(ax, predict(model, climate; threshold=false), colormap=:linear_worb_100_25_c53_n256, colorrange=(0, 1))
  lines!(ax, mx, linestyle=:dash, color=:black)
  lines!(ax, boundaries, color=:grey20)
  Colorbar(f[1,2], hm)
  current_figure()
  ```
]

There is quite a lot more information we could extract from this model. For now, we will move on to the prediction under a climate change scenario.

= Retrieving future climate data

Getting information about future climates requires at least to specify the projection we want. Here, we will look at SSP1-RCP2.6 under the GFDL-ESM4 GCM.

```julia
proj = Projection(SSP126, GFDL_ESM4)
```

Actually getting the layers is very similar to the current climate data, and we simply provide an additional argument (the projection), as well as the timespan for which we want the data.

```julia
future = Vector{SDMLayer{Float32}}(
  rasterdata, proj, mx;
  timespan = Dates.Year(2041) => Dates.Year(2070)
)
mask!(future, mx)
reconcile!(future)
```

As our model is already trained, we can directly produce the future range prediction with:

```julia
predict(model, future)
```

This will generate @fig-first-model-future-prediction, which uses the same colorscale as @fig-first-model-spatial-prediction.

#calepin.chunk(
  label: "fig-first-model-future-prediction",
  fig-caption: [Projected distribution of _Hypomyces lactifluorum_ under future climate conditions (2041-2070) using the SSP1-RCP2.6 emissions scenario and GFDL-ESM4 global climate model. The comparison with present-day predictions reveals shifts in suitable habitat distribution in response to anticipated climate change.],
  fig-alt-text: "Heat map of Mexico showing projected future (2041-2070) model predictions with color gradient indicating species presence probability",
  fig-device-format: "png",
)[
  ```julia
  f = Figure()
  ax = Axis(f[1,1])
  poly!(ax, boundaries, color=:grey90)
  hm = heatmap!(ax, predict(model, future; threshold=false), colormap=:linear_worb_100_25_c53_n256, colorrange=(0, 1))
  lines!(ax, mx, linestyle=:dash, color=:black)
  lines!(ax, boundaries, color=:grey20)
  Colorbar(f[1,2], hm)
  current_figure()
  ```
]

We will now move on to the final step: looking at range contraction and expansion.

= Predicting range contraction

Based on the predicted ranges, we can generate a layer of gain and loss with the `gainloss` function.

```julia
current_range = predict(model, climate)
future_range = predict(model, future)
```

It happens that the future data have pixels that are not present in current data (or the other way around), so it is good practice to make sure that the two ranges are matching:

```julia
mask!(future_range, current_range)
```

Note that the modification is done in-place, and we can now pass these two ranges to the `gainloss` function.

```julia
gl = gainloss(
    current_range,
    future_range
)
```

This returns a layer with three possible values: `-1` is range lost, `0` is range kept, and `1` is range gained. All other pixels are hidden, so we only see the area that was covered by the range at at least one of the timepoints.

In @fig-first-model-gainloss, we look at the contraction in the habitat (in orange), when compared to what is kept (black), and gained (teal).

#calepin.chunk(
  label: "fig-first-model-gainloss",
  fig-caption: [Range dynamics of _Hypomyces lactifluorum_ between current and projected future climate conditions. Black areas represent stable habitat where suitable conditions persist across both time periods. Orange areas indicate range contraction or loss of suitable habitat.],
  fig-alt-text: "Map of Mexico showing habitat changes with orange areas for loss, black for maintained habitat, and teal for gained habitat",
  fig-device-format: "png",
)[
  ```julia
  f = Figure()
  ax = Axis(f[1,1])
  poly!(ax, boundaries, color=:grey90)
  heatmap!(ax, gl, colorrange=(-1, 1), colormap=[:orange, :black, :teal])
  lines!(ax, mx, linestyle=:dash, color=:black)
  lines!(ax, boundaries, color=:grey20)
  current_figure()
  ```
]

= Quantifying range loss by bioregion

We will bring this analysis to a close, by reporting the fraction of habitat lost across different bioregions #cite(<dine17ecore>). First, we will grab a bioregion dataset, and intersect it with the area of interest.

```julia
bioregions = intersect(getpolygon(PolygonData(OneEarth, Bioregions)), mx)
```

We can get a list of all ecoregions within our study area.

```julia
uniqueproperties(bioregions)["Name"]
```

In order to estimate the area that undergoes change, or remains constant, we will do two things. First, we identify the part of the gain/loss map that correspond to losses (`gl.<0`), then turn off all pixels that are _not_ habitat lost, and finally use the `cellarea` function to get the size of each pixel, in km².

```julia
lost_area = cellarea(nodata(gl .< 0, false))
current_area = cellarea(nodata(current_range, false))
```

We can use the `byzone` function to apply some operation (here, the sum) to our layers, within the regions, as accessed by some property. This last element is important, as the bioregion data have additional properties that we may want to use for calculations.

```julia
lost_surface = byzone(sum, lost_area, bioregions, "Name")
current_surface = byzone(sum, current_area, bioregions, "Name")
```

All that is left to do is a little bit of dictionary creation, in order to btain the proportion of the habitat that is expected to be lost across the ecoregions in which the species was initially predicted to be present:

```julia
fraction_lost = Dict{String,Float64}()
for region in keys(current_surface)
    is_lost = lost_surface[region] / current_surface[region]
    if !isnan(is_lost)
        fraction_lost[region] = is_lost
    end
end
fraction_lost
```

And so ends our tutorial!

= What next?

We have produced a first model, and covered quite a lot of ground. The next steps are either to keep reading through the worked examples, in order to get additional tips on how the pieces of the package fit together.

Alternatively, if you already have concrete steps in mind, the _Guides_ section of the manual is built around steps in a data analysis project, and go into more details (and variations!) for most of the package functionalities.

As always, the _Explanations_ section provide background information, and the _Reference_ section will have concrete, easy to digest infos-sheets on most elements of the package.
