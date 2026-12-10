#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [Shift and rotate])
#show: usecase.with(
  related: (
    "shiftandrotate",
    "findrotation",
    "quantiletransfer",
    "quantiletransfer!",
  ),
)

In this tutorial, we will apply the "Shift and Rotate" technique #cite(<ridd24gener>) to generate realistic maps of predictors to provide a null sample for the performance of an SDM. We will also look at the quantile mapping function, which ensures that the null sample has the exact same distribution of values compared to the original data.

```julia
aoi = getpolygon(PolygonData(NaturalEarth, Countries))["Belize"]
extent = SDT.boundingbox(aoi; padding = 3.5)
land = getpolygon(PolygonData(NaturalEarth, Land))
landmass = clip(land, extent)
```

We will grab a layer of temperatures from CHELSA v2.1 #cite(<karg17clima>):

```julia
provider = RasterData(CHELSA2, BioClim)
L = SDMLayer(provider, landmass)
mask!(L, landmass)
```

= Layer interpolation

In order to facilitate the search for rotation parameters, it is a good idea to downscale the layer a little, which we can do with `interpolate`:

```julia
NS = ceil.(Int, size(L) ./ 5)
P = interpolate(L; dest = L.crs, newsize = NS)
```

We will interpolate it so that each cell is about 25 times as large as before, and has the same projection as the original layer. This is useful because the search for a rotation requires to assess many candidates, and so we will save time by working with a smaller layer.

At this point, we can collect the actual area that we want to replace with shifted and rotated values:

```julia
C = trim(mask(P, aoi))
```

The current state of our dataset is presented in @fig-snr-firstmap.

#calepin.chunk(
  label: "fig-snr-firstmap",
  fig-caption: [Area to shift and rotate (opaque colors), and the region in which we will look for suitable shifts and rotations (transparent).],
  fig-alt-text: "Map of Belize showing the area to rotate amongst the pool of possible places in which the rotation will be calculated.",
  fig-device-format: "png",
)[
```julia
f = Figure()
ax = Axis(f[1, 1]; aspect = DataAspect())
heatmap!(ax, P; colormap = Reverse(:batlowW), alpha = 0.5, colorrange = extrema(P))
lines!(ax, landmass; color = :grey50)
hm = heatmap!(ax, C; colormap = Reverse(:batlowW), colorrange = extrema(P))
lines!(ax, aoi; color = :black)
Colorbar(f[1, 2], hm; label = "Average temperature")
current_figure()
```
]

= Searching for a rotation

With the two layers, we will now attempt to identify a shift and a rotation. Conceputally, we are attempting to figure out how we can rotate the Earth underneath our layer of interest, both across the latitude and longitude axes, and also along the axis that goes through the center of the layer, while keeping all the cells in the layer having a value.

```julia
θ = findrotation(C, P)
```

This output represents the rotation as a shift in latitude and longitude, and then a rotation around the axis. It is returned as a tuple, which can be passed to the `rotator` closure, which handles the actual rotation:

```julia
𝑹 = rotator(θ...)
```

The shift in latitude and longitude can be done in any order, but the rotation is done last. Internally, the functions will always perform these steps in the same order. @fig-snr-rotation shows the original layer, as well as the coordinates of the points from which its replacement values will be drawn.

#calepin.chunk(
  label: "fig-snr-rotation",
  fig-caption: [Data from @fig-snr-firstmap with the identified shift and rotation represented.],
  fig-alt-text: "Map of Belize showing the area to rotate and the identified rotation.",
  fig-device-format: "png",
)[
```julia
f = Figure()
ax = Axis(f[1, 1]; aspect = DataAspect())
hm = heatmap!(ax, P; colormap = Reverse(:batlowW), alpha = 0.4)
lines!(ax, landmass; color = :grey50)
poly!(ax, aoi; color = :orange, alpha = 0.5)
lines!(ax, aoi; color = :orange)
scatter!(ax, 𝑹(lonlat(C)); color = :black, markersize = 4, alpha = 0.5)
Colorbar(f[1, 2], hm; label = "Average temperature")
current_figure()
```
]

= Shift and rotate

This rotation function can then be applied to the `shiftandrotate` function, in order to create a modified version of the original layer. We can now apply this transformation to the original (full resolution) data. We will start by trimming the layers to the extent of the area of interest:

```julia
X =[trim(l) for l in mask(L, aoi)];
```

We now generate the shifted and rotated version:

```julia
M = shiftandrotate(X, L, 𝑹);
```

We can check the version of the shifted and rotated layer in its full resolution:

#calepin.chunk(
  label: "fig-snr-replaced",
  fig-caption: [Result of applying the rotation identified in @fig-snr-rotation.],
  fig-alt-text: "Map of Belize showing the area after the rotation.",
  fig-device-format: "png",
)[
```julia
f = Figure()
ax = Axis(f[1, 1]; aspect = DataAspect())
heatmap!(ax, P; colormap = Reverse(:batlowW), alpha = 0.5)
lines!(ax, landmass; color = :grey50)
hm = heatmap!(ax, M[1]; colormap = Reverse(:batlowW), colorrange = extrema(P))
lines!(ax, aoi; color = :black)
Colorbar(f[1, 2], hm; label = "Average temperature")
current_figure()
```
]

= Dealing with changes in distributions

In this section, we will compare the distributions of the values in the original layer (what was in the raw data) to the values we got in the shifted and roated layer. These are expected to differ for three reasons. First, the range of values (extrema) may not be the same. Second, the shape of the distribution may not be the same, even if we rescale values to have the same extrema. Finally, the spatial distribution of the values is different. Arguably, only this later difference is relevant, so we can go look for a way to align the distribution of values while retaining the spatial differences.

Before we do this, let's compare the value distributions we are currently dealing with (@fig-snr-distrib-diagnostic).

#calepin.chunk(
  label: "fig-snr-distrib-diagnostic",
  fig-caption: [Comparison of the original distribution of temperatures (actual data), as well as the values replaed using shift and rotate.],
  fig-alt-text: "Comparison of the two distributions.",
  fig-device-format: "png",
)[
```julia
f = Figure()
ax = Axis(f[1, 1])
density!(
    ax,
    X[1];
    label = "True values",
    color = :grey80,
    strokecolor = :black,
    linestyle = :dash,
    strokewidth = 1,
)
density!(
    ax,
    M[1];
    label = "Shift and rotate",
    color = :transparent,
    strokecolor = :orange,
    linestyle = :solid,
    strokewidth = 1,
)
axislegend(ax; position = :lt)
ylims!(ax; low = 0)
current_figure()
```
]

At this stage, we can ensure that although the spatial structure of this layer has changed, it will have the same distribution of values as the original layer. This can be done with the quantile transfer function:

```julia
Q = quantiletransfer(M, X);
```

This function will first calculate the quantiles of every cell in the first (target) layer, then replace by the value corresponding to this quantile in the second (reference) layer. As a result, the distribution of the target layer is updated to become that of the reference layer.

#calepin.elements.callout(kind: "tip", title: [Fun with quantiles!])[
  Quantile transfert can be used to ask all sorts of very fun questions, like "Where would reindeer live in Malawi if it had the same climate as Norway?". But more importantly, in the context of shift and rotate, this allows us to change the spatial structure of the predictors while keeping their range and distribution identical.
]

We check that the updated layer has the correct distribution, which is to say, the same as the original layer.

#calepin.chunk(
  label: "fig-snr-distrib-confirmation",
  fig-caption: [Comparison of the original distribution of temperatures (actual data), as well as the values replaed using shift and rotate.],
  fig-alt-text: "Comparison of the two distributions.",
  fig-device-format: "png",
)[
```julia
f = Figure()
ax = Axis(f[1, 1])
density!(
    ax,
    X[1];
    label = "True values",
    color = :grey80,
    strokecolor = :black,
    linestyle = :dash,
    strokewidth = 1,
)
density!(
    ax,
    M[1];
    label = "Shift and rotate",
    color = :transparent,
    strokecolor = :orange,
    linestyle = :solid,
    strokewidth = 1,
)
density!(
    ax,
    Q[1];
    label = "After transfer",
    color = :transparent,
    strokecolor = :red,
    strokewidth = 2,
)
axislegend(ax; position = :lt)
ylims!(ax; low = 0)
current_figure()
```
]
