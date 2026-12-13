#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Multivariate transformations])
#show: usecase

The purpose of this vignette is to demonstrate how we can use the `MultivariateStats` package on layers. This functionality is supported through an extension, which is only active when the `MultivariateStats` package is loaded.

```julia
using MultivariateStats
```

The support is currently limited to PCA (but adding more transformations is not particulary difficult).

```julia
aoi = getpolygon(PolygonData(OpenStreetMap, Places); place="Ile de France")
dataprovider = RasterData(CHELSA2, BioClim)
L = Vector{SDMLayer{Float32}}(dataprovider, aoi; layers = 1:19)
mask!(L, aoi)
reconcile!(L)
```

We can fit a PCA on these layers:

```julia
M = fit(PCA, L; maxoutdim = 2)
```

We can generate the layers that correspond to the principal components, using `predict`:

```julia
X = predict(M, L)
```

#calepin.elements.callout(kind: "caution", title: [Data leakage])[
  Transforming the layers before extracting the values of environmental conditions for SDMs creates data leakage and should _never_ be done. `SDeMo` handles projections the correct way.
]

We can look at the two principal components for this projection:

```julia
#| label: "fig-mvar-projection"
#| fig-device-format: "png"
#| fig-caption: "Projection of the input layers after the PCA."
f = Figure()
pc1 = Axis(f[1,1], aspect=DataAspect())
pc2 = Axis(f[2,1], aspect=DataAspect())
heatmap!(pc1, X[1], colormap=:broc, colorrange=(-100, 100))
heatmap!(pc2, X[2], colormap=:broc, colorrange=(-100, 100))
for pc in [pc1, pc2]
  lines!(pc, aoi, color=:black)
  hidespines!(pc)
  hidedecorations!(pc)
end
current_figure()
```