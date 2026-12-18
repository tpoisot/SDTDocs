#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Spatial boundaries])
#show: usecase

In this vignette, we will use the `SpatialBoundaries` package #cite(<stry23spati>), which helps to identify spatial boundaries through spatial wombling.

As this is an extension, we need to load the package:

```julia
using SpatialBoundaries
```

We will illustrate this approach on a dataset of predicted evergreen broadleaf forest #cite(<bona23curre>):

```julia
import STAC
olm = STAC.Catalog("https://s3.eu-central-1.wasabisys.com/stac/openlandmap/catalog.json");
collection = olm["biomes_biome6k.tropical.evergreen.broadleaf.forest"];
item = collection.items["biomes_biome6k.tropical.evergreen.broadleaf.forest_19790101_20131231"];
aoi = getpolygon(PolygonData(OneEarth, Bioregions))["Central Congolian Tropical Forests"]
L = SDMLayer(item.assets["biomes_biome6k.tropical.evergreen.broadleaf.forest_p_1km_a"], aoi)
mask!(L, aoi)
```

We can check that the layer looks correct:

```julia
#| fig-device-format: "png"
f = Figure()
ax = Axis(f[1,1]; aspect=DataAspect())
hm = heatmap!(ax, L, colormap=:Greens)
lines!(ax, aoi, color=:black)
hidedecorations!(ax)
hidespines!(ax)
Colorbar(f[1,2], hm)
current_figure()
```

To get the spatial boundaries, we call the `wombling` method on a layer (single-variable wombling) or a vector of layers (average wombling, incl. mean angular direction):

```julia
W = wombling(L);
```

This is returned as a named tuple with three entries: the `rate` (a rate of changed expressed in the units of the input layer), the `direction` (given as wind direction, _i.e._ from where the change is coming), and finally the `wombling` object used internally).


```julia
#| fig-device-format: "png"
f = Figure()
ax = Axis(f[1,1]; aspect=DataAspect())
hm = heatmap!(ax, W.rate, colormap=:speed)
lines!(ax, aoi, color=:black)
hidedecorations!(ax)
hidespines!(ax)
Colorbar(f[1,2], hm)
current_figure()
```

We can get a sense of which cells are candidate boundaries, by picking the top 5%:

```julia
import Statistics
cutoff = Statistics.quantile(W.rate, 0.95)
candidates = (W.rate .>= cutoff)
nodata!(candidates, false)
```

This is represented in the following figure:

```julia
#| fig-device-format: "png"
f = Figure()
ax = Axis(f[1,1]; aspect=DataAspect())
hm = heatmap!(ax, W.rate, colormap=:speed)
scatter!(ax, candidates, color=:red, markersize=2)
lines!(ax, aoi, color=:black)
hidedecorations!(ax)
hidespines!(ax)
Colorbar(f[1,2], hm)
current_figure()
```

More importantly, we may want to look at the _direction_ of change:

```julia
#| fig-device-format: "png"
f = Figure()
ax = Axis(f[1,1]; aspect=DataAspect())
hm = heatmap!(ax, deg2rad.(W.direction), colormap=:brocO, colorrange=(0, 2π))
lines!(ax, aoi, color=:black)
hidedecorations!(ax)
hidespines!(ax)
Colorbar(f[1,2], hm)
current_figure()
```

It is usually more meaningful to represent this on a circular radius:

```julia
#| fig-device-format: "png"
f = Figure()
ax = PolarAxis(f[1, 1]; theta_0 = -pi / 2, direction = -1)
scatter!(ax, deg2rad.(W.direction), W.rate, color=:black, markersize=4)
current_figure()
```