#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Burning values in a layer])
#show: usecase.with(
  related: (
    "burnin",
    "burnin!",
  ),
)

In some situations, we may want to replace the values in a layer with values from a non-layer object. This can be done with the `burnin` function.

We will illustrate this with a layer of elevation data over the Lanaudière région in Québec.

```julia
using STAC
biab = STAC.Catalog("https://stac.geobon.org/");
aoi = getpolygon(PolygonData(OpenStreetMap, Places); place="Lanaudière")
elev = SDMLayer(biab["earthenv_topography"].items["elevation"].assets["elevation"], aoi)
mask!(elev, aoi)
```

The data are given in meters, which we can check by looking at the highest value (Montagne Noire in Saint-Donat, around 850 meters a.s.l.)

```julia
maximum(elev)
```

The `burnin` function (and its mutating equivalent `burnin!`) will take a vector of values, and put it back in the layer in the order at which these values would be collected from the matrix (_i.e._ the order in which `values(layer)` returns them, of the row order of `Matrix(layers)`). If you want to think about this in more spatial terms, the `lonlat` function will return the coordinates of points in the exact order where they should appear in `burnin`.

In order to do the most baffling thing possible, transform metric elevation data in feet, we can do something like:

```julia
m = values(elev)
m .*= 3.28084
elev_ft = burnin(elev, m)
```

This gives us a layer where the values are updated. If you are not sure about the order in which values should be entered, this is the order returned by `findall(layer.indices)`.

Using `burnin` is extremely useful when we want to lift numerical values out of a layer to perform a calculation that does not require spatial information. One of our most common uses cases is to rely on more advanced ML frameworks for prediction (like `Flux`, `BetaML`, or our curently unreleased `BART` package), and then re-inject the prediction into a layer.
