#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Reprojecting data])
#show: usecase.with(
  related: (
    "interpolate",
    "projection",
    "reproject",
  ),
)

In this vignette, we will use functions related to projection to ensure that the data are represented correctly.

We will work on the bigfoot sightings in Oregon:

```julia
records = OccurrencesInterface.__demodata()
landmass = getpolygon(PolygonData(OpenStreetMap, Places); place = "Oregon")
records = Occurrences(mask(records, landmass))
```

We get the data for temperature:

```julia
provider = RasterData(CHELSA2, BioClim)
L = SDMLayer(provider, landmass; layer=1)
mask!(L, landmass)
```

= The projection system

The package will always assume that coordinates for non-layer objects are WGS84. This is described with more depth in the page on design choices for the entire package.

For layers, the projection can be looked at with

```julia
projection(L)
```

The package will very flexibly work with an EPSG identifier (`"EPSG:XXXX"`), an ESRI identifier (`"ESRI:XXXX"`), a Proj string (`"+proj=..."`), or WKT. Internally, this will be matched to the correct representation for the relevant reprojection/interpolation operation.

= Interpolation of layers

In order to bring this to a locally relevant projection (#link("https://epsg.io/2992")[EPSG:2292]), we need to interpolate this layer:

```julia
P = interpolate(L; dest="EPSG:2292")
```

Instead of a string, we can also use the output of `projection` on a layer in the CRS we want to project to.

We can check that the layer has been projected:

#calepin.chunk(
  label: "fig-oregon-projection",
  fig-device-format: "png",
  fig-caption: [Reprojected environmental layer for Oregon.],
  fig-alt-text: "Heat map showing environmental data layer reprojected to a local coordinate system",
)[
  ```julia
  heatmap(P)
  ```
]

The `interpolate` method can be used with the initial layer projection but a different target size, which may be useful to ensure that two layers become compatible.

= Reprojection of occurrence data

Occurrences can be reprojected in the same way:

```julia
reproject(records, "EPSG:2292") |> first
```

Only the points are returned, but they are returned in the order in which the occurrences themselves are stored. If a model is georeferenced, it can be used as an argument to `reproject` and its projected coordinates will be returned.

Note that if we have a layer already, we can achieve the same result with:

```julia
reproject(records, projection(P)) |> first
```

= Reprojection of polygon data

All polygon objects are accepted by `reproject`:

#calepin.chunk(
  label: "fig-oregon-projection-full",
  fig-device-format: "png",
  fig-caption: [Reprojected environmental layer with occurrence points and landmass boundary.],
  fig-alt-text: "Heat map showing reprojected environmental data with black dots for occurrence points and black lines for landmass",
)[
  ```julia
  f = Figure()
  ax = Axis(f[1,1], aspect=DataAspect())
  hm = heatmap!(ax, P)
  scatter!(ax, reproject(records, "EPSG:2292"), color=:black)
  lines!(ax, reproject(landmass, "EPSG:2292"), color=:black)
  hidespines!(ax)
  hidedecorations!(ax)
  current_figure()
  ```
]