#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Layers and occurrences])
#show: usecase

In this vignette, we will illustrate how layers and occurrences can interact. We will look at some of the demonstration data from the `OccurrencesInterface` package, which are Sasquatch sightings.

```julia
aoi = getpolygon(PolygonData(OpenStreetMap, Places); place="Nevada")
records = OccurrencesInterface.__demodata()
records = Occurrences(mask(records, aoi));
```

We will also grab a layer, in order to show how networks and layers are related.

```julia
temperature = SDMLayer(RasterData(CHELSA2, AverageTemperature), aoi)
mask!(temperature, aoi)
```

= Accessing layers with an occurrence

Layers can be accessed using an occurence to extract the values at this point:

```julia
temperature[first(records)]
```

What is happening behind the scene is that layers can be accessed by a longitude/latitude pair, which is quite obviously contained within the occurrence information:

```julia
place(first(records))
```

Note that if an occurrence has no spatial information, accessing layer information will not result in an error. We can illustrate this by creating an un-georeferenced occurrence:

```julia
testocc = Occurrence(; what="A mock species", presence=true)
place(testocc)
```

And accessing the layer with it.

```julia
temperature[testocc]
```

= Accessing layers with multiple occurrences

The entire logic from the previous section applies when using a vector of occurrences (or more generally, anything that is an `AbstractOccurrenceCollection`):

```julia
extrema(temperature[records])
```

This is different from the extrema of the entire layer:

```julia
extrema(temperature)
```

Note that, again, the un-georeferenced occurrences are not used when extracting data this way.

= Generating a layer from occurrences

A set of occurrences can be turned into a layer, as long as one has a reference layer to work from:

```julia
mask(temperature, records)
```

Note that by default, this returns an `SDMLayer{Bool}`, but we can force the layer cells to contain the _number_ of occurrences:

```julia
mask(temperature, records, Float16)
```

This is useful if one wants to operate based on the number or density of observations. For example, a number of observations per squared kilometers is given by

```julia
mask(temperature, records, Float16) / cellarea(temperature)
```

= Generating occurrences from layers

Occurrences can be re-generated from a layer with type `SDMLayer{Bool}`, in which case cells with `true` get turned into an occurrence, and cells with `false` will be turned into an absence. This 

```julia
pres = Occurrences(nodata(mask(temperature, records), false); entity="Bigfoot")
length(pres)
```

This approach is useful if you want to get the center of each cell that is occupied by a given type of observation. Note that there is a second way to generate this information by passing it _two_ layers (one where sites with presences are valued, one where sites with absences are valued).

This conversion is usually done internally, and _must_ use the `entity` keyword as this data is not embedded within the layer.