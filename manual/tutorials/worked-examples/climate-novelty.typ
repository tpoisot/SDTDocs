#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Climate novelty])
#show: usecase.with(
  related: (
    "layers",
    "mosaic",
  ),
)

In this tutorial, we will download historical and projected future climate data, measure the climate novelty for each pixel, and provide a map showing this climate novelty.

Accessing future data involves the `Dates` standard library, to make an explicit reference to years in the dataset.

```julia
using Statistics
import Dates
```

= Accessing historical climate data

In order to only load a reasonable amount of data, we will specify a polygon for the area we are interested in.

```julia
aoi = getpolygon(PolygonData(OpenStreetMap, Places); place = "Laurentides")
```

Note that the bounding box is given in WGS84. Although layers can use any projection, we follow the GeoJSON specification and use WGS84 for point data. This includes species occurrence, and all polygons.

We will get the BioClim data from CHELSA v2. CHELSA v2 #cite(<karg17clima>) offers access to the 19 original bioclim variable, and their projection under a variety of CMIP6 models/scenarios. These are pretty large data (the resolution is 30s of arc), and so this operation may take a while in terms of download/read time. The first time you run this command will download the data, and the next calls will read them from disk.

```julia
dataprovider = RasterData(CHELSA2, BioClim)
```

We can search the layer that correspond to annual precipitation and annual mean temperature in the list of provided layers:

```julia
layers_code = findall(
    v -> contains(v, "Annual Mean Temperature") | contains(v, "Annual Precipitation"),
    layerdescriptions(dataprovider),
)
```

The first step is quite simply to grab the reference state for the annual precipitation, by specifying the layer and the polygon:

```julia
historical = Vector{SDMLayer}(dataprovider, aoi; layers = layers_code)
mask!(historical, aoi)
```

Although we specificed a polygon, the entire layer has been downloaded, so if we want to use it in another area, it will simply be read from the disk, which will be much faster. Note that downloading a layer with a polygon will not by default mask the layer, so we do this immediately after downloading.

We can have a little look at this dataset by checking the density of the values for the first layer (we can pass a layer to a `Makie` function directly):

#calepin.chunk(
  label: "fig-distribution-precipitation",
  fig-device-format: "png",
  fig-caption: [Distribution of historical annual precipitation values across the Laurentides region.],
  fig-alt-text: "Histogram showing the distribution of precipitation values across the study area with grey colored bars",
)[
  ```julia
  f, ax, plt = hist(
      historical[1]; color = (:grey, 0.5),
      figure = (; size = (800, 300)),
      axis = (; xlabel = layerdescriptions(dataprovider)[layers_code[1]]),
      bins = 100,
  )
  ylims!(ax; low = 0)
  hideydecorations!(ax)
  current_figure()
  ```
]

= Accessing future climate data

In the next step, we will download the projected climate data under SSP1-RCP2.6. This requires setting up a projection object, which is composed of a scenario and a model. This information is used by the package to verify that this combination exists within the dataset we are working with.

```julia
projection = Projection(SSP126, GFDL_ESM4)
```

Future data are available for different years, so we will take a look at what years are available:

```julia
available_timeperiods = SimpleSDMDatasets.timespans(dataprovider, projection)
```

If we do not specify an argument, the data retrieved will be the ones for the closest timespan. Getting the projected temperature is the same call as before, except we now pass additional arguments – the projection and the timespan. Again, note that we are using the shorthand `Vector{SDMLayer}` constructor to avoid having to write a loop:

```julia
projected = Vector{SDMLayer}(
    dataprovider,
    projection,
    aoi;
    layers = layers_code,
    timespan = Dates.Year(2041) => Dates.Year(2070)
)
mask!(projected, aoi)
```

= Re-scaling the variables

In order to compare the variables, we will first re-scale them so that they have mean zero and unit variance. More accurately, because we want to compare the historical and projected data, we will use the mean and standard deviation of the historical data as the baseline:

```julia
μ, σ = mean.(historical), std.(historical)
```

We can now generate the corrected layers:

```julia
cr_historical = (historical .- μ) ./ σ;
cr_projected = (projected .- μ) ./ σ;
```

Note that these operations are applied to `historical` and `projected`, which are both vectors of layers. This is because we can broadcast operations on layers as if they were regular Julia arrays.

= Measuring climate novelty

We will use a simple measure of climate novelty, which is defined as the smallest Euclidean distance between a cell in the raster and all the possible cells in the future raster, as in #cite(<fitz18how>, form: "prose").

To have a way to store the results, we will start by making a copy of one of the input rasters:

```julia
Δclim = similar(cr_historical[1])
```

And then, we can loop over the positions to find the minimum distance. To speed up the calculation, we will store the values of the projected layers in their own objects first:

```julia
vals = values.(cr_projected)

for position in keys(cr_historical[1])
    dtemp = (cr_historical[1][position] .- vals[1]) .^ 2.0
    dprec = (cr_historical[2][position] .- vals[2]) .^ 2.0
    Δclim[position] = minimum(sqrt.(dtemp .+ dprec))
end
```

Because we have stored the information about the smallest possible distance directly inside the raster, we can plot it. Large values on this map indicate that this area will experience more novel climatic conditions under the scenario/model we have specified.


#calepin.chunk(
  label: "fig-euclidean-novelty",
  fig-device-format: "png",
  fig-caption: [Climate novelty index across the Laurentides region, computed as Euclidean distance from historical climate conditions (1979–2010) to the nearest climate state in GFDL-ESM4 projections under SSP3-7.0 by 2081–2100. Larger values indicate areas where future climate conditions will be more dissimilar from the recent past.],
  fig-alt-text: "Heat map showing climate novelty index for the Laurentides region with color gradient and black boundary line",
)[
  ```julia
  fig, ax, hm = heatmap(
      Δclim;
      colormap = :tempo,
      figure = (; size = (600, 400)),
      axis = (; aspect = DataAspect()),
  )
  lines!(ax, aoi; color = :black)
  hidespines!(ax)
  hidedecorations!(ax)
  Colorbar(
      fig[1, 1],
      hm;
      label = "Climatic novelty",
      alignmode = Inside(),
      width = Relative(0.4),
      valign = :bottom,
      halign = :left,
      tellheight = false,
      tellwidth = false,
      vertical = false,
  )
  current_figure()
  ```
]
