#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [Spatial thinning])
#show: usecase.with(related: ("thin",))

To illustrate spatial thinning, we will look at observations of the sasquatch in the USA. The polygon is clipped to focus on the continental US.

This is the polygon we use (only for illustration purposes).

```julia
aoi = getpolygon(PolygonData(NaturalEarth, Countries))["United States of America"]
aoi = clip(aoi, (left=-140., right=-50., top=50., bottom=20.))
```

The sigthings data themselves are distributed with the `OccurrencesInterface` package, and are already given as an `Occurrences` object.

```julia
records = Occurrences(mask(OccurrencesInterface.__demodata(), aoi));
```

In @fig-thin-diagnostic, we can see that the observations are _very_ clustered, which makes this dataset a good candidate for thinning.

#calepin.chunk(
  label: "fig-thin-diagnostic",
  fig-device-format: "png",
  fig-caption: [Spatial distribution of sasquatch sightings across the continental United States showing extreme spatial clustering. Dark green points indicate individual occurrence records, while the grey boundary delineates the study area polygon. The highly non-random aggregation of observations suggests pronounced sampling bias that necessitates spatial thinning to reduce spatial autocorrelation.],
  fig-alt-text: "Map showing dense clustering of occurrence points before spatial thinning",
)[
```julia
f = Figure(; size=(600, 300))
ax = Axis(f[1,1], aspect=DataAspect())
poly!(ax, aoi, color=:grey98)
lines!(ax, aoi, color=:grey10)
scatter!(ax, records, color=:darkgreen, markersize=4)
hidespines!(ax)
hidedecorations!(ax)
current_figure()
```
]

We start by getting a thinned version where a point will have no neighbors within a 60km radius. The `thin` function needs two arguments: the georeferenced occurrences, and a radius in kilometers.

```julia
thinned = thin(records, 60.);
```

Internally, the algorithm we use for thining tends to remain efficient until the distance requested is much smaller than the average distance between pairs of neighboring points. In other words, asking for occurrences separated by 50km will be much faster than asking for occurrences separated by 1km.

The points we get after this step should respect the spatial structure of the data, but be much sparser, which we verify in @fig-thin-final.


#calepin.chunk(
  label: "fig-thin-final",
  fig-device-format: "png",
  fig-caption: [Comparison of sasquatch occurrence data before and after spatial thinning with a 60 km distance threshold. Light grey points represent the original approx. 2000 spatially clustered observations, while dark green points show the resulting approx. 150 thinned records where no two occurrences fall within 60 km of each other. This reduction substantially decreases spatial autocorrelation while preserving the overall geographic pattern of sightings. It also results in a lighter model.],
  fig-alt-text: "Map showing original dense occurrences in grey and thinned subset in dark green after applying spatial filtering",
)[
```julia
f = Figure(; size=(600, 300))
ax = Axis(f[1,1], aspect=DataAspect())
poly!(ax, aoi, color=:grey98)
scatter!(ax, records, color=:grey80, markersize=12)
lines!(ax, aoi, color=:grey10)
scatter!(ax, thinned, color=:darkgreen, markersize=4)
hidespines!(ax)
hidedecorations!(ax)
current_figure()
```
]

Note that the algorithm works with some stochasticity, so it is a good idea to either set the RNG seed before proceeding, or to run it several time to check that the specific points retained do not change the results too much.