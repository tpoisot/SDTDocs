#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Neutral landscapes])
#show: usecase

The purpose of this vignette is to demonstrate how we can use the `NeutralLandscapes` package to generate random spatial structures #cite(<with97appli>). This functionality is supported through an extension, which is only active when the `NeutralLandscapes` package is loaded. This package is similar to `nlmpy` #cite(<ethe15nlmpy>).

```julia
using NeutralLandscapes
```

Generating a neutral landscape is simply achieved through an overload of the `SDMLayer` constructor, taking a neutral landscape maker, and a size:

```julia
L = SDMLayer(DiamondSquare(), (90, 180))
```

This layer is presented below:

```julia
#| fig-device-format: "png"
heatmap(L)
```

If we have a layer already, it can be used in place of the size argument, in which case the mask of the layer is also preserved. This is useful to rapidly fill layers that have the same structure with random data.

```julia
aoi = getpolygon(PolygonData(NaturalEarth, Countries))["Panama"]
T = SDMLayer(RasterData(CHELSA2, AverageTemperature), aoi)
mask!(T, aoi)
L = SDMLayer(DiamondSquare(0.1), T)
```

The output of this is shown below:

```julia
#| fig-device-format: "png"
f = Figure()
ax = Axis(f[1,1]; aspect=DataAspect())
heatmap!(ax, L)
lines!(ax, aoi, color=:black)
current_figure()
```

Finally, the `SDMLayer` constructor, when used this way, accepts keyword arguments like the `crs` of the layer, as well as its `x` and `y` fields. This is important if you want to ensure that the generated data can be overlaid on an actual layer with coordinates and projections.
