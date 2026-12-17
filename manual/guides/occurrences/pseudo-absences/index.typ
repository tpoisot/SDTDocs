#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Pseudo-absences])
#show: usecase.with(related: ("pseudoabsencemask", "backgroundpoints"))

In this vignette, we will generate some background points (pseudo-absences) using the different algorithms present in the package. The pseudo-absences are generated through the `PseudoAbsences` component package.

Pseudo-absence generation requires occurrences super-imposed on a layer, so we will collect a few occurrences, an area of interest, and a layer:

```julia
records = OccurrencesInterface.__demodata()
landmass = getpolygon(PolygonData(OpenStreetMap, Places); place = "Idaho")
records = Occurrences(mask(records, landmass))
dataprovider = RasterData(CHELSA2, AverageTemperature)
layer = SDMLayer(dataprovider, landmass)
mask!(layer, landmass)
```

= Mask for presence data

Pseudo-absences generation always starts by masking a layer by the observations. The output of this command is a layer with Boolean values, where the cells in which at least one occurrence is reported are `true`.

#calepin.elements.callout(kind: "note", title: [About gridding of occurrences])[
  Note that the transformation of point occurrences into a grid in a raster is a form of spatial thinning #cite(<stee21spati>).
]

```julia
presencelayer = mask(layer, records)
```

This layer will be used as an argument for the generation of backgroundpoints or pseudo-absences (we will get back to the difference later on). The second argument is an algorithm to generate a mask the actual pseudo-absences, with possibly its keywords arguments.

= Generation of a mask for pseudo-absences

The generation of a mask is a very important step, as it will be used to sample positions for the pseudo-absences themselves. If the mask is made of boolean values, all sites are sampled equiprobably; if not, the sampling is proportionaly to the value of each cell.

For example, we can implement the 0.5° far method #cite(<barb12selec>):

```julia
pamask = pseudoabsencemask(WithoutDegrees, presencelayer; distance = 0.5, absolute=true)
```

The pseudo-absence mask that we generate with this line is shown in @fig-pa-degrees.

#calepin.chunk(
  label: "fig-pa-degrees",
  fig-device-format: "png",
  fig-caption: [Area in which pseudo-absences can be sampled, which are guaranteed to be at least 0.5 degrees away from a grid cell that contains at least one occurrence.],
  fig-alt-text: "Map of 0.5 degrees away for pseudo-absences",
)[
  ```julia
  f = Figure()
  ax = Axis(f[1,1]; aspect=DataAspect())
  poly!(ax, landmass, color=:grey90)
  lines!(ax, landmass, color=:black)
  heatmap!(ax, pamask; colormap = cgrad([:transparent, :white]; alpha = 0.3))
  scatter!(ax, records; color = :black)
  hidespines!(ax)
  hidedecorations!(ax)
  current_figure()
  ```
]

We can also generate pseudo-absence masks within a given range of radius from any observation #cite(<voll19bunch>). Note that the distance here is given in kilometers, but see `BetweenDegrees`.

```julia
pamask = pseudoabsencemask(BetweenRadius, presencelayer; closer = 25.0, further = 90.0)
```

This mask is shown in @fig-pa-between.

#calepin.chunk(
  label: "fig-pa-between",
  fig-device-format: "png",
  fig-caption: [Area in which pseudo-absences can be sampled, within a range of distances.],
  fig-alt-text: "Map of rings around occurrences",
)[
  ```julia
  f = Figure()
  ax = Axis(f[1,1]; aspect=DataAspect())
  poly!(ax, landmass, color=:grey90)
  lines!(ax, landmass, color=:black)
  heatmap!(ax, pamask; colormap = cgrad([:transparent, :white]; alpha = 0.3))
  scatter!(ax, records; color = :black)
  hidespines!(ax)
  hidedecorations!(ax)
  current_figure()
  ```
]

In order to generate _background points_, the `pseudoabsencemask` function can take the keyword `background=true`, in which case occupied cells can also be used in the pseudo-absences layer. This is mostly used with Maxent.

= Weighted selection of pseudo-absences

The pseudo-absence mask can be generated as a layer of floating point values, in which case the cells will be sampled proportionally to their value. A common example is to use `DistanceToEvent`, which returns the distance to the nearest cell that contains an observation:

```julia
dte = pseudoabsencemask(DistanceToEvent, presencelayer)
```

This is shown in @fig-pa-dte

```julia
#| label: "fig-pa-dte"
#| fig-device-format: "png"
#| fig-caption: "Pseudo-absence weighted mask."
f = Figure()
ax = Axis(f[1,1]; aspect=DataAspect())
poly!(ax, landmass, color=:grey90)
lines!(ax, landmass, color=:black)
heatmap!(ax, dte; colormap = Reverse(:Greys))
scatter!(ax, records; color = :black)
hidespines!(ax)
hidedecorations!(ax)
current_figure()
```

We can specify the function that is used by the mask; this function gets _all_ the distances to all cells with an event, and must return a scalar. By default, this is `minimum`, but we can use the same approach to look over more occurrences. When using the distance to an event, the pseudo-absence mask is sensitive to isolated occurrences. We can minimise this effect by looking at the average distance of the 5 nearest neighbors:

```julia
import Statistics
function nearestfive(x::Vector{<:Real})
  return Statistics.mean(x[partialsortperm(x, 1:5)])
end
dte5 = pseudoabsencemask(DistanceToEvent, presencelayer; f=nearestfive)
```

Compare the output of this, shown in @fig-pa-dte-five, to the version that considered all cells individually in @fig-pa-dte; this is likely to minimize the impact of very isolated observations.

```julia
#| label: "fig-pa-dte-five"
#| fig-device-format: "png"
#| fig-caption: "Pseudo-absence weighted mask by looking at the average distance over the five nearest cells."
f = Figure()
ax = Axis(f[1,1]; aspect=DataAspect())
poly!(ax, landmass, color=:grey90)
lines!(ax, landmass, color=:black)
heatmap!(ax, dte5; colormap = Reverse(:Greys))
scatter!(ax, records; color = :black)
hidespines!(ax)
hidedecorations!(ax)
current_figure()
```

One common use-case of this approach is to limit the surface available for pseudo-absences to a radius away from observation, or more complex pseudo-absence schemes #cite(<voll19bunch>):

```julia
dtemask = nodata(dte5, d -> (90. >= d)) .> 0
```

The version with averaged distance over the closest five observations, as well as a minimum buffer of 90km, is shown in @fig-pa-dte-five-buffer.

```julia
#| label: "fig-pa-dte-five-buffer"
#| fig-device-format: "png"
#| fig-caption: "Pseudo-absence weighted mask with a buffer of 90km around the nearest cluster of five observations."
f = Figure()
ax = Axis(f[1,1]; aspect=DataAspect())
poly!(ax, landmass, color=:grey90)
lines!(ax, landmass, color=:black)
heatmap!(ax, dtemask; colormap = cgrad([:white, :white]; alpha = 0.3))
scatter!(ax, records; color = :black)
hidespines!(ax)
hidedecorations!(ax)
current_figure()
```

= Selection of pseudo-absences

The selection of pseudo-absences requires a mask and a number of pseudo-absences to draw:

```julia
absencelayer = backgroundpoints(pamask, 2sum(presencelayer))
```

The outcome of this step is shown in @fig-pa-pa. We have generated two pseudo-absences for each cell with at least one occurrence.

#calepin.chunk(
  label: "fig-pa-pa",
  fig-device-format: "png",
  fig-caption: [Area in which pseudo-absences can be sampled, within a range of distances, and an illustration of the sampled pseudo-absences.],
  fig-alt-text: "Map of rings around occurrences with pseudo-absences",
)[
  ```julia
  f = Figure()
  ax = Axis(f[1,1]; aspect=DataAspect())
  poly!(ax, landmass, color=:grey90)
  lines!(ax, landmass, color=:black)
  heatmap!(ax, pamask; colormap = cgrad([:transparent, :white]; alpha = 0.3))
  scatter!(ax, records; color = :black)
  scatter!(ax, absencelayer; color = :red)
  hidespines!(ax)
  hidedecorations!(ax)
  current_figure()
  ```
]
