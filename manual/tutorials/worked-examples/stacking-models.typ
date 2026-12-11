#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Stacking models])
#show: usecase

In this vignette, we will build a model for the distribution of _Juniperus ashei_, and use this prediction in order to create a model of _Setophaga chrysoparia_. _S. chrysoparia_ is using the bark of _J. ashei_ to construct its nest, and we want to examine what type of effect we would observe of the prediction for the tree on the prediction for the bird.

Our workflow for this vignette is as follows:

```d2
#| echo: false
vars: {
  d2-config: {
    layout-engine: tala
  }
}

direction: right

gbif: "GBIF data" {
  tree: "Tree obs."
  bird: "Bird obs."
}

prediction: "Predictions" {
  tree: "P(tree)"
  bird: "P(bird)"
}

clim: "Climate data"
treemod: "Tree SDM"
birdmod: "Bird SDM"
clim -> treemod
gbif.tree -> treemod
treemod -> prediction.tree
prediction.tree -> birdmod
clim -> birdmod
gbif.bird -> birdmod
birdmod -> prediction.bird
```

= Loading the data

We start by retrieving the dataset for this vignette. Because we will be working with a very large extent, we will thin the occurrences dataset to 10 kilometers.

```julia
records = GBIF.download("0015240-261203113834103")
tree = Occurrences(filter(r -> startswith("Juniper")(entity(r)), elements(records)));
tree = Occurrences(thin(tree, 10.));
bird = Occurrences(filter(r -> startswith("Setophaga")(entity(r)), elements(records)));
bird = Occurrences(thin(bird, 10.));
```

We will set up our study area, as well as the rest of the surrounding landmass:

```julia
aoi = getpolygon(PolygonData(OpenStreetMap, Places); place="Texas")
landmass = clip(
    getpolygon(PolygonData(NaturalEarth, Land)),
    SDT.boundingbox(aoi)
)
aoi = intersect(aoi, landmass)
```

The dataset that we start from is visualized in @fig-stack-occ.

#calepin.chunk(
  label: "fig-stack-occ",
  fig-device-format: "png",
  fig-caption: [Distribution of the thinned occurrences for the two species.],
  fig-alt-text: "Distribution of the thinned occurrences for the two species",
)[
```julia
f = Figure()
ax = Axis(f[1,1], aspect=DataAspect())
poly!(ax, landmass, color=:grey95)
lines!(ax, landmass, color=:black)
lines!(ax, aoi, color=:black, linestyle=:dash)
scatter!(tree, color=:green)
scatter!(bird, color=:blue)
silhouetteplot!(ax, -105., 27.5, Phylopic.imagesof("Setophaga"); markersize = 60, color=:blue)
silhouetteplot!(ax, -103., 27.5, Phylopic.imagesof("Juniperus"); markersize = 60, color=:green)
tightlimits!(ax)
current_figure()
```
]

We can now retrieve the layers.

```julia
L = Vector{SDMLayer{Float32}}(RasterData(CHELSA2, BioClim), aoi)
L = [interpolate(l, dest=l.crs, newsize=(300, 300)) for l in L]
mask!(L, aoi)
```

Note that we reduce the size of our layers, in order to speed up the analysis.

= A model for the tree

We start by generating pseudo-absences, using the surface range envelope #cite(<barb12selec>) approach, where the pseudo-absences are selected within the bounding box of observations.

```julia
treepresence = mask(first(L), tree)
treemask = pseudoabsencemask(SurfaceRangeEnvelope, treepresence)
treeabsence = backgroundpoints(treemask, 2sum(treepresence))
```

We will use a fast model here, and constrain the variables list to include average temperature and total annual precipitation.

```julia
model_tree = SDM(PCATransform, NaiveBayes, L, treepresence, treeabsence)
variables!(model_tree, ForwardSelection; included=[1,12])
```

We can now generate the layer of predicted tree presence:

```julia
treeprediction = predict(model_tree, L; threshold=false)
```

This prediction is visualized in @fig-stack-tree -- we are now going to use this layer as an input for the bird model.

#calepin.chunk(
  label: "fig-stack-tree",
  fig-device-format: "png",
  fig-caption: [Predicted tree presence based on the selected bioclimatic variables.],
  fig-alt-text: "Predicted tree presence based on the selected bioclimatic variables.",
)[
```julia
f = Figure()
ax = Axis(f[1,1], aspect=DataAspect())
poly!(ax, landmass, color=:grey95)
hm = heatmap!(ax, treeprediction, colormap=:Greens, colorrange=(0,1))
lines!(ax, landmass, color=:black)
lines!(ax, aoi, color=:black)
Colorbar(f[1,2], hm)
current_figure()
```
]

#calepin.elements.callout(kind: "note", title: [Model performance])[
  The model for the tree is not particularly strong -- the purpose of this vignette is not model improvement, so this is fine, but this is not a particularly good prediction.
]

= A model for the bird

In order to use the tree prediction in the bird model, we create a copy of the layers, and add the prediction:

```julia
B = copy.(L)
push!(B, treeprediction)
```

We can then go through the exact same steps, in order to come up with the bird pseudo-absences:

```julia
birdpresence = mask(first(B), bird)
birdmask = pseudoabsencemask(SurfaceRangeEnvelope, birdpresence)
birdabsence = backgroundpoints(birdmask, 2sum(birdpresence))
```

Note that we will constrain the bird model to use the tree prediction:

```julia
model_bird = SDM(RawData, NaiveBayes, B, birdpresence, birdabsence)
variables!(model_bird, ForwardSelection; included=[20])
```

And we can make the prediction for the bird distribution:

```julia
birdprediction = predict(model_bird, B; threshold=false)
```

This is presented in @fig-stack-bird.

#calepin.chunk(
  label: "fig-stack-bird",
  fig-device-format: "png",
  fig-caption: [Predicted bird presence based on the selected bioclimatic variables.],
  fig-alt-text: "Predicted bird presence based on the selected bioclimatic variables.",
)[
```julia
f = Figure()
ax = Axis(f[1,1], aspect=DataAspect())
poly!(ax, landmass, color=:grey95)
hm = heatmap!(ax, birdprediction, colormap=:Blues, colorrange=(0,1))
lines!(ax, landmass, color=:black)
lines!(ax, aoi, color=:black)
Colorbar(f[1,2], hm)
current_figure()
```
]

= Model interpretation

We will start by looking at the partial response of the bird model to the tree prediction:


```julia
p = collect(LinRange(0.0, 1.0, 100))
X, y = explainmodel(PartialResponse, model_bird, 20, p; threshold=false, inflated=false)
Y = zeros(length(y), 50)
for i in axes(Y, 2)
    _, Y[:,i] = explainmodel(PartialResponse, model_bird, 20, p; threshold=false, inflated=true)
end
```

We will summarise the inflated partial responses by looking at the 5#super[th] and 95#super[th] quantiles, as well as the median

```julia
import Statistics
Q = mapslices(x -> Statistics.quantile(x, [0.05, 0.5, 0.95]), Y, dims=2);
```

This result is presented in @fig-stack-partialresponse. The message is quite clear: an increase in the predicted tree score results in a higher prediction for the bird, _but_ there are areas of high tree suitability that can be associated to low bird suitability.

#calepin.chunk(
  label: "fig-stack-partialresponse",
  fig-device-format: "png",
  fig-caption: [Effect on increasing the tree prediction on the bird prediction.],
  fig-alt-text: "Effect on increasing the tree prediction on the bird prediction.",
)[
```julia
f = Figure()
ax = Axis(f[1,1], aspect=DataAspect(), xlabel="P(tree)", ylabel="P(bird)")
band!(ax, X, Q[:,1], Q[:,3], color=:grey95, strokewidth=1, strokecolor=:grey50)
lines!(ax, X, Q[:,2], color=:black, linewidth=3)
xlims!(ax, (0, 1))
ylims!(ax, (0, 1))
current_figure()
```
]

We can start by measuring the normalized difference between the bird prediction and the tree prediction, to identify areas that are more suitable to the tree than they are to the bird:

```julia
ndi = (treeprediction - birdprediction)/(birdprediction + treeprediction)
```

We present this information in @fig-stack-ndi.

#calepin.chunk(
  label: "fig-stack-ndi",
  fig-device-format: "png",
  fig-caption: [Predicted bird presence based on the selected bioclimatic variables.],
  fig-alt-text: "Predicted bird presence based on the selected bioclimatic variables.",
)[
```julia
f = Figure()
ax = Axis(f[1,1], aspect=DataAspect())
poly!(ax, landmass, color=:grey95)
hm = heatmap!(ax, ndi, colorrange=(-1, 1), colormap=:cork)
lines!(ax, landmass, color=:black)
lines!(ax, aoi, color=:black)
Colorbar(f[1,2], hm)
current_figure()
```
]

We can also represent the effect of tree prediction on bird predictions, using visualisations for Shapley values #cite(<wado23shapl>), where positive values indicate that the local tree prediction makes the local bird prediction more likely. This is presented in @fig-stack-shap.

#calepin.chunk(
  label: "fig-stack-shap",
  fig-device-format: "png",
  fig-caption: [Spatial effect of the predicted tree presence on the predicted bird presence.],
  fig-alt-text: "Spatial effect of the predicted tree presence on the predicted bird presence.",
)[
```julia
v20 = explainmodel(ShapleyMC, model_bird, 20, B; threshold=false)
f = Figure()
ax = Axis(f[1,1], aspect=DataAspect())
poly!(ax, landmass, color=:grey95)
hm = heatmap!(ax, v20, colorrange=(-0.2, 0.2), colormap=Reverse(:vik))
lines!(ax, landmass, color=:black)
lines!(ax, aoi, color=:black)
Colorbar(f[1,2], hm)
current_figure()
```
]

Finally, we can look at which variable is the most important (has the largest absolute Shapley value) across space:

```julia
S = [
    explainmodel(ShapleyMC, model_bird, v, B; threshold=false)
    for v in variables(model_bird)
]

vnames = [
    v == 20 ? "P(tree)" : "BIO$(v)"
    for v in variables(model_bird)
]

n = length(S)
c = Makie.categorical_colors(:tab20, n)

m = mosaic(argmax, S)
```

This is presented in @fig-stack-mostimp.

#calepin.chunk(
  label: "fig-stack-mostimp",
  fig-device-format: "png",
  fig-caption: [Spatial effect of the predicted tree presence on the predicted bird presence.],
  fig-alt-text: "Spatial effect of the predicted tree presence on the predicted bird presence.",
)[
```julia

f = Figure()
ax = Axis(f[1, 1], aspect=DataAspect())
poly!(ax, landmass, color=:grey95)
hm = heatmap!(ax, m, colorrange=(1, n), colormap=c)
lines!(ax, landmass, color=:black)
lines!(ax, aoi, color=:black)
Legend(
    f[2, 1],
    [
        PolyElement(; color=c[i]) for
        i in 1:n
    ],
    vnames;
    orientation=:horizontal,
    nbanks=1
)
current_figure()
```
]