#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [Tessellation])
#show: usecase.with(related: (
  "tessellate",
  "SpeciesDistributionToolkit.keeprelevant!",
  "SpeciesDistributionToolkit.keeprelevant",
))

It is possible to generate tessellations (homogenous tilings of a surface) from several type of objects.

We will start by getting the different type of data that can be used to generate a tessellation, starting with polygons:

```julia
EUR = getpolygon(PolygonData(NaturalEarth, Countries))["Region" => "Europe"]
pol = EUR["Switzerland"]
bb = SDT.boundingbox(pol; padding = 0.5)
EUR = clip(EUR, bb)
```

We will grab a layer of temperatures, for illustrations:

```julia
layer = SDMLayer(RasterData(CHELSA2, AverageTemperature); bb...)
mask!(layer, pol)
```

Finally, we want the tesselation to be in a location-relevant projection, so we will define it now:

```julia
proj = "EPSG:2056"
```

= Generating a tessellation

The `tessellate` function has method for layers, occurrences (including SDMs), and polygons. They all share the same options.

We star by generating a tessellation where each division of the space has a surface that is equivalent to a circle with a radius of 20km.

```julia
T = tessellate(pol, 20.0)
```

In this case, each tile will have a surface that is (in km²) approx.

```julia
π * 20^2
```

In cases where it is easier to think about the surface that we want each tile to cover, the transformation is simple:

```julia
area = 300.0
r = sqrt(area / π) 
T = tessellate(pol, r)
```

Note here that the tesselation is returned as a `FeatureCollection`, so plotting it is easy. In @fig-tessellation-first, we can get a few fundamental insights about the tesselations. First, they cover _all_ of the object given as an input. Second, the default is polygons laying on their flat side. Finally, the projection is WGS84 by default.

#calepin.chunk(
  label: "fig-tessellation-first",
  fig-device-format: "png",
  fig-caption: [Tessellation of Switzerland using hexagonal tiles with a nominal radius of approximately 17.5 km (equivalent to 300 km² area per hexagon). The green polygons overlay the Swiss boundary (black line) within the broader European context (grey boundaries). This default hexagonal tessellation demonstrates complete spatial coverage where tiles remain aligned with their flat side horizontal orientation.],
  fig-alt-text: "Map showing a polygon tessellated into tiles with green overlay and boundaries",
)[
  ```julia
  f = Figure()
  ax = Axis(f[1, 1]; aspect = DataAspect())
  lines!(ax, EUR; color = :grey40)
  poly!(ax, pol; color = :grey85)
  lines!(ax, pol; color = :black)
  poly!(ax, T; color = (:green, 0.2))
  lines!(ax, T; color = :green)
  tightlimits!(ax)
  current_figure()
  ```
]

= Types of tiling

The `tile` argument determines which type of tiling is created, and the different options are `:hexagons` (@fig-tessellation-first), `:squares` (@fig-tessellation-squares), and `:triangles`. When using `:hexagons` or `:triangles`, the `pointy` (boolean) keyword can be used to have the pointy side up.

The distance given as the second argument to `tessellate` is handled in the same way for all type of tiles. First, the function calculates the area that would be covered by a circle with this radius. Second, the function generates the characteristic length of each tiling shape (side for a square, circumradius for an hexagons, altitude for a triangle) that gives it the same surface as this circle.

#calepin.chunk(
  label: "fig-tessellation-squares",
  fig-device-format: "png",
  fig-caption: [Square tessellation of Switzerland using the same 300 km² area per tile as the hexagonal example. The square tiles (shown in green) provide an alternative geometric approach that often simplifies certain analyses. Comparison with the hexagonal tessellation illustrates how different tile geometries maintain identical area coverage while affecting boundary adjacency relationships.],
  fig-alt-text: "Map showing a polygon tessellated into square tiles with green overlay",
)[
  ```julia
  T = tessellate(pol, r; tile = :squares)
  f = Figure()
  ax = Axis(f[1, 1]; aspect = DataAspect())
  lines!(ax, EUR; color = :grey40)
  poly!(ax, pol; color = :grey85)
  lines!(ax, pol; color = :black)
  poly!(ax, T; color = (:green, 0.2))
  lines!(ax, T; color = :green)
  tightlimits!(ax)
  current_figure()
  ```
]

= Projections

The tiling will by default be generated using long./lat., but it is possible to use any different projection. When generating a tiling in long./lat., the distance is converted to a number of degrees _at the median latitude of the input_.

```julia
T = tessellate(pol, r; tile = :squares, proj = proj)
```

The output is now given in @fig-tessellation-proj. Note that the coordinates are in lat./lon. even after the projection (but use `reproject` as needed).

#calepin.chunk(
  label: "fig-tessellation-proj",
  fig-device-format: "png",
  fig-caption: [Square tessellation of Switzerland generated using an equal-area projection (EPSG:2056, Swiss LV95). Using a projection appropriate to the region ensures that tile sizes maintain consistent actual ground area. This approach is particularly important for analyses requiring accurate spatial representation in regions where distortion at standard projections becomes problematic.],
  fig-alt-text: "Map showing tessellated polygon tiles with green coloring on projected geometry",
)[
  ```julia
  f = Figure()
  ax = Axis(f[1, 1]; aspect = DataAspect())
  lines!(ax, EUR; color = :grey40)
  poly!(ax, pol; color = :grey85)
  lines!(ax, pol; color = :black)
  poly!(ax, T; color = (:green, 0.2))
  lines!(ax, T; color = :green)
  tightlimits!(ax)
  current_figure()
  ```
]

#calepin.elements.callout(kind: "tip", title: [Preventing shapes from being distorted])[
  In cases where the projection distorts the geometry of the tiles a lot, it is advised to use the `densify` keyword argument to specify a number of additional points to draw on each side of the tile. This will mostly be useful at very high (in absolute values) latitudes.
]

= Properties of tessellations

All tessellations are returned as a `FeatureCollection` with different properties. By default, they will only get a `"__centroid"` property giving the center of mass of each polygon in the tiling. We can see where the centroids are in @fig-tessellation-centroids. The position of the centroids will depend on the geometry of the tile.

#calepin.chunk(
  label: "fig-tessellation-centroids",
  fig-device-format: "png",
  fig-caption: [Tessellation of Switzerland showing the centroid location (green dots) for each hexagonal tile. The centroid position is automatically calculated as the geometric center of mass for each polygon. These centroids are essential reference points for zonal statistics, allowing efficient aggregation of environmental or occurrence data to tile-based summaries.],
  fig-alt-text: "Map showing tessellated polygon with green dots marking the centroid of each tile",
)[
  ```julia
  centroids = uniqueproperties(T)["__centroid"]
  f = Figure()
  ax = Axis(f[1, 1]; aspect = DataAspect())
  lines!(ax, EUR; color = :grey40)
  poly!(ax, pol; color = :grey85)
  lines!(ax, pol; color = :black)
  scatter!(ax, centroids; color = :green)
  tightlimits!(ax)
  current_figure()
  ```
]

When the tiling is generated from a layer, each polygon will get the number of cells within it:

```julia
T = tessellate(layer, r; tile = :hexagons, pointy = true, proj = proj)
```

This value is stored in the `"__cells"` property. This information is extremely relevant, as the polygons will be larger than the layer in order to ensure that every cell is within a tile. This is illustrated in @fig-tessellation-cells.

#calepin.chunk(
  label: "fig-tessellation-cells",
  fig-device-format: "png",
  fig-caption: [Tessellation of Switzerland based on temperature layer data, with each hexagonal tile colored according to the number of raster cells it contains. Tiles generated from layer data automatically include a cell count property, as tiles extend beyond the layer boundary to ensure complete coverage. This visualization reveals spatial variation in cell density influenced by both tile geometry and underlying raster resolution.],
  fig-alt-text: "Map showing tessellated polygon with individual cells outlined",
)[
  ```julia
  f = Figure()
  ax = Axis(f[1, 1]; aspect = DataAspect())
  lines!(ax, EUR; color = :grey40)
  poly!(ax, pol; color = :grey85)
  lines!(ax, pol; color = :black)
  for f in T.features
      poly!(
          ax,
          f;
          color = f.properties["__cells"],
          colorrange = extrema(uniqueproperties(T)["__cells"]),
          colormap = :Greens,
      )
  end
  lines!(ax, T; color = :green)
  tightlimits!(ax)
  current_figure()
  ```
]

We can also generate a tesselation from a collection of occurrences.

```julia
records = GBIF.download("10.15468/dl.wye52h")
T = tessellate(records, r; tile = :hexagons, proj = proj)
```

When generated from a collection of occurrences, the tiles wil get a `"__presences"` and `"__absences"` property, with the number of presences and absences. Note that this also works with `AbstractSDM` models, as they support the occurrences interface. We use this in @fig-tessellation-presences to show the number of presences.

#calepin.chunk(
  label: "fig-tessellation-presences",
  fig-device-format: "png",
  fig-caption: [Hexagonal tessellation of Switzerland colored by species occurrence counts in each tile. The tessellation was generated from GBIF occurrence records, with each tile receiving automatic properties for presence counts (shown here) and absence counts. The spatial variation in green coloring reflects sampling intensity and species distribution patterns across the study area.],
  fig-alt-text: "Map showing tessellated hexagons with color representing presence counts in each tile",
)[
  ```julia
  f = Figure()
  ax = Axis(f[1, 1]; aspect = DataAspect())
  lines!(ax, EUR; color = :grey40)
  poly!(ax, pol; color = :grey85)
  lines!(ax, pol; color = :black)
  for f in T.features
      poly!(
          ax,
          f;
          color = f.properties["__presences"],
          colorrange = extrema(uniqueproperties(T)["__presences"]),
          colormap = :Greens,
      )
  end
  lines!(ax, T; color = :green)
  tightlimits!(ax)
  current_figure()
  ```
]

Note a very important feature of tessellations here – they are sparse, and will only return polygons that are relevant to the object we are interested in.

= Removing tiles without relevance

The (unexported) `keeprelevant` and `keeprelevant!` methods can be used to filter any tiling. For example, we can generate a tiling from a layer, then refine it so it only covers a given occurrence dataset:

```julia
T = tessellate(layer, r; tile = :squares, proj = proj)
P = SDT.keeprelevant(T, records) 
```

Note that this will result in a tessellation with the properties gained from the layer and the occurrences:

```julia
keys(uniqueproperties(P))
```

In @fig-tessellation-keeprelevant, we overlay the original tessellation with the selected cells, which have at least one occurrence.

#calepin.chunk(
  label: "fig-tessellation-keeprelevant",
  fig-device-format: "png",
  fig-caption: [Refined tessellation showing only tiles that contain at least one occurrence record, displayed with a green color gradient representing presence counts. The green outline shows the original complete tessellation, while the colored hexagons represent tiles retained by the keeprelevant operation. This filtering approach produces a sparse tessellation optimized for analysis of specific occurrence datasets.],
  fig-alt-text: "Map showing original tessellation overlay with selected tiles containing at least one occurrence highlighted",
)[
  ```julia
  f = Figure()
  ax = Axis(f[1, 1]; aspect = DataAspect())
  lines!(ax, EUR; color = :grey40)
  poly!(ax, pol; color = :grey85)
  lines!(ax, pol; color = :black)
  for f in P.features
      poly!(
          ax,
          f;
          color = f.properties["__presences"],
          colorrange = extrema(uniqueproperties(P)["__presences"]),
          colormap = :Greens,
      )
  end
  lines!(ax, T; color = :green)
  tightlimits!(ax)
  current_figure()
  ```
]

= Zonal statistics

The tessellations can be used for zonal statistics:

```julia
using Statistics
T = tessellate(layer, r; tile = :squares, proj = proj)
M = mosaic(mean, layer, T, "__centroid")
```

In @fig-tessellation-zonal, we show the average temperature within each tile.

#calepin.chunk(
  label: "fig-tessellation-zonal",
  fig-device-format: "png",
  fig-caption: [Zonal statistics summary of mean temperature values aggregated to each square tile across Switzerland. The heatmap displays temperature estimates for each tessellation unit, computed using the mosaic function that applies a statistical function (mean) to raster data grouped by tessellation polygons. This approach enables efficient spatial aggregation of continuous environmental variables for downstream analyses.],
  fig-alt-text: "Heat map showing tessellated squares with color representing average temperature values in each tile",
)[
  ```julia
  f = Figure()
  ax = Axis(f[1, 1]; aspect = DataAspect())
  lines!(ax, EUR; color = :grey40)
  poly!(ax, pol; color = :grey85)
  heatmap!(ax, M; colormap = :Greens)
  lines!(ax, pol; color = :black)
  tightlimits!(ax)
  current_figure()
  ```
]
