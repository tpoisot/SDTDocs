#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Pseudo-absences and background])
#show: usecase.with(related: ("pseudoabsencemask", "backgroundpoints",))

n this vignette, we will generate some background points (pseudo-absences) using the different algorithms present in the package. The pseudo-absences are generated through the `PseudoAbsences` component package.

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