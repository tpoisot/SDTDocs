#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Mapping SDM uncertainty])
#show: usecase.with(
  related: (
    "Conformal",
    "cellarea",
  ),
)

In this tutorial, we will use conformal prediction to identify areas in space in which a SDM is uncertain about the outcome of presence and absence of the species #cite(<pois26confo>).

= Assembling the dataset

We will work on the distribution of Sasquatch observations in Oregon.

```julia
records = OccurrencesInterface.__demodata()
landmass = getpolygon(PolygonData(OpenStreetMap, Places); place = "Oregon")
records = Occurrences(mask(records, landmass))
spatial_extent = SpeciesDistributionToolkit.boundingbox(landmass)
```

We will use the usual suite of bioclim variables:

```julia
provider = RasterData(CHELSA2, BioClim)
L = Vector{SDMLayer{Float32}}(provider, landmass)
mask!(L, landmass)
```

We now generate the pseudo-absences:

```julia
presencelayer = mask(first(L), records)
absencemask =
    pseudoabsencemask(BetweenRadius, presencelayer; closer = 40.0, further = 125.0)
absencelayer = backgroundpoints(absencemask, 3sum(presencelayer))
```

= Training the initial model

The model for this tutorial is a PCA followed by logistic regression, with two-directional variable selection.

```julia
model = SDM(PCATransform, Logistic, L, presencelayer, absencelayer)
variables!(model, BackwardSelection)
variables!(model, ForwardSelection)
```

#calepin.elements.callout(kind: "important", title: [Model performance])[
  Conformal prediction requires a good model - it is important to cross-validate the model before calibrating the conformal predictor.
]

```julia
cv = crossvalidate(model, kfold(model))
println("""
Validation MCC: $(mcc(cv.validation)) ± $(ci(cv.validation))
Training MCC:   $(mcc(cv.training)) ± $(ci(cv.training))
""")
```

We will now generate our initial prediction (in space), which is shown in @fig-conformal-prediction.

```julia
Y = predict(model, L; threshold = false)
```

#calepin.chunk(
  label: "fig-conformal-prediction",
  fig-device-format: "png",
  fig-caption: [Initial prediction with the regular model.],
  fig-alt-text: "Initial prediction with the regular model.",
)[
  ```julia
  f = Figure(; size = (500, 350))
  ax = Axis(f[2, 1]; aspect = DataAspect())
  hm = heatmap!(ax, Y; colormap = Reverse(:navia))
  lines!(ax, landmass; color = :black)
  scatter!(
      ax,
      model;
      color = labels(model),
      marker = [l ? :cross : :hline for l in labels(model)],
      colormap = [:red, :orange],
  )
  hidedecorations!(ax)
  hidespines!(ax)
  Colorbar(f[1, 1], hm; label = "Model score", vertical = false)
  current_figure()
  ```
]

= Conformal classification

The first step is to train a conformal wrapper around our model, with an α value (risk) of 5%:

```julia
conformal = train!(Conformal(0.05), model)
```

This model uses the same interface for prediction as any other model, so we can call `predict` on a vector of layers. Note that in this case, we get four different outputs, corresponding to Boolean layers for all possible outcomes.

```julia
present, absent, unsure, undetermined = predict(conformal, Y)
present
```

Note that if we want to get a single outcome, for example only the unsure predictions, we can pass it as a final argument to `predict` (this is not a keyword!):

```julia
unsure = predict(conformal, Y, Set([true, false]))
```

We will turn this prediction into a polygon, which will help with some of the plotting we will do next:

```julia
uns = polygonize(unsure)
```

= Visualizing uncertain areas

We can now visualize the part of the landscape where the model is confident about presence (dark green), where the outcome is uncertain (shaded area), and the areas where the model is certain about absence (light grey):

#calepin.chunk(
  label: "fig-conformal-prediction",
  fig-device-format: "png",
  fig-caption: [Identification of the uncertain and certain areas.],
  fig-alt-text: "Identification of the uncertain and certain areas.",
)[
  ```julia
  f = Figure(; size = (500, 350))
  ax = Axis(f[1, 1]; aspect = DataAspect())
  heatmap!(ax, nodata(present, false); colormap = [:darkgreen])
  poly!(ax, uns; color = :darkgreen, alpha = 0.2)
  lines!(
      ax,
      crosshatch(uns; spacing = 0.15, angle = 45);
      color = :darkgreen,
      alpha = 0.5,
      linestyle = :dashdot,
  )
  lines!(ax, uns; color = :darkgreen, linewidth = 0.5)
  lines!(ax, landmass; color = :black)
  scatter!(
      ax,
      records;
      color = :white,
      strokecolor = :orange,
      strokewidth = 1,
      markersize = 9,
  )
  hidedecorations!(ax)
  hidespines!(ax)
  current_figure()
  ```
]

= Conformal boostrapping

In this section, we will rely on conformal prediction and boostrapping to provide a more quantitative estimate of outcome uncertainty.

#calepin.elements.callout(kind: "caution", title: [This is not best practice])[
  Nothing that follows is a published technique, or even a particularly well tested idea. This section is included for the purpose of (i) notetaking, as this may be an idea worth exploring, and (ii) illustrating how the package can be used to do new things relatively easily.
]

We start by wrapping our model into a bagged ensemble of 50 sub-models:

```julia
bagged = Bagging(model, 50)
train!(bagged)
```

We will re-calibrate the conformal predictor:

```julia
risklevel!(conformal, 0.05)
train!(conformal, model)
```

Because the bagged model is an homogenous ensemble, we can write our own `consensus` function to aggregate the outcome of each of the models in the ensemble. What we are after is, simply put, the proportion of models that, when passed to the conformal predictor, return a decision of "ambiguous", i.e. they can support both the `true` and `false` outcomes.

```julia
isunsure = (x) -> count(isequal(Set([true, false])), predict(conformal, x)) / length(x)
```

With this function written, we can get the summary of how many models return the unsure decision, for each point in the layer:

```julia
B = predict(bagged, L; threshold = false, consensus = isunsure)
```

This layer is shown in @fig-conformal-boostrap.

#calepin.chunk(
  label: "fig-conformal-boostrap",
  fig-device-format: "png",
  fig-caption: [Identification of the uncertain and certain areas. following non-parametric boostrap.],
  fig-alt-text: "Identification of the uncertain and certain areas. following non-parametric boostrap.",
)[
  ```julia
  f = Figure(; size = (500, 350))
  ax = Axis(f[2, 1]; aspect = DataAspect())
  hm = heatmap!(ax, B; colormap = Reverse(:batlowW))
  lines!(ax, landmass; color = :black)
  Colorbar(f[1, 1], hm; label = "Fraction of unsure samples", vertical = false)
  hidedecorations!(ax)
  hidespines!(ax)
  current_figure()
  ```
]
