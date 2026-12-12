#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Landcover consensus])
#show: usecase.with(
  related: (
    "mosaic",
  ),
)

In this vignette, we will look at the different landcover classes in the Laurentides, Lanaudière, and Mauricie regions of Québec. This is an opportunity to see how we can edit, mask, and aggregate data for processing. 

The first step is to download a polygon that represents out study area. This is important not only for visualization, but because we will use this information to read only the relevant part of the data, as well as masking the rasters.

```julia
laurentides = getpolygon(PolygonData(OpenStreetMap, Places); place = "Laurentides")
lanaudiere = getpolygon(PolygonData(OpenStreetMap, Places); place = "Lanaudière")
mauricie = getpolygon(PolygonData(OpenStreetMap, Places); place = "Mauricie")
aoi = vcat(lanaudiere, laurentides, mauricie)
```

= Downloading and masking the data

We can grab all the layers from a STAC catalogue:

```julia
using STAC
biab = STAC.Catalog("https://stac.geobon.org/");
n_layers = length(biab["earthenv_landcover"].items)
stack = SDMLayer{Float32}[
  SDMLayer(biab["earthenv_landcover"].items["class_$(i)"].assets["class_$(i)"]; SDT.boundingbox(aoi)...)
  for i in 1:n_layers
]
```

The name of the variable (`stack`) is a little misleading, as the packages have no concept of what a stack of raster is. We use this as a shorthand, but stacks of layers are simply vectors or layers.

The rasters are not automatically cropped when retrieved with a polygon, so we will need to mask the entire stack at once.

```julia
mask!(stack, aoi)
```

= Generating the consensus landcover map

At this point, we are ready to get the most important land use category for each pixel, using the `mosaic` function:

```julia
consensus = mosaic(argmax, stack)
```

The `mosaic` function looks at all the layers in its second argument, and applies the first argument (a function). This is functionally equivalent to `map`, but the results are returned as a layer.

In order to represent the output, we will define a color palette corresponding to the different categories in our data:

```julia
landcover_colors = [
    colorant"#117733",
    colorant"#668822",
    colorant"#99BB55",
    colorant"#55aa22",
    colorant"#ddcc66",
    colorant"#aaddcc",
    colorant"#44aa88",
    colorant"#88bbaa",
    colorant"#bb0011",
    :aqua,
    colorant"#FFEE88",
    colorant"#5566AA",
];
```

We can check which categories are actually represented in the consensus map:

```julia
repr = sort(unique(values(consensus)))
```

We can now create our plot:

#calepin.chunk(
  label: "fig-consensus-landcover",
  fig-device-format: "png",
  fig-caption: [Consensus landcover classification for the Laurentides region (as well as two other, mid regions) synthesized from the `EarthEnv` landcover dataset.],
  fig-alt-text: "Heat map showing different landcover types across the Laurentides region (and two other less beautiful regions) with color gradient representing different categories of land-use.",
)[
```julia
landcover_types = layers(RasterData(EarthEnv, LandCover))
fig = Figure(; size = (900, 700))
panel = Axis(
    fig[1, 1];
    xlabel = "Easting",
    ylabel = "Northing",
    aspect = DataAspect(),
)
hidedecorations!(panel)
hidespines!(panel)
heatmap!(
    panel,
    consensus;
    colormap = landcover_colors[repr],
)
lines!(panel, aoi; color = :black)
Legend(
    fig[2, 1],
    [
        PolyElement(; color = landcover_colors[repr][i]) for
        i in eachindex(landcover_colors[repr])
    ],
    landcover_types[repr];
    orientation = :horizontal,
    nbanks = 4,
)
current_figure()
```
]