#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [Bring your own data])
#show: usecase.with(related: ("Occurrence",))

You can use your own data in the package.

= Layers

The `SDMLayer` function can take a single path to a geotiff file as its first argument. It will return this file as a layer. If the file is a multi-band geotiff, use the `bandnumber` keyword.

= Polygons

The `geojson` function takes a single path to a geojson file as its first argument. It will preserve metadata and properties.

= Occurrences

Reading ones' own occurrence data can be very easily achieved with the `OccurrencesInterface` package. The `Occurrence` type takes all-optional information `what`, `presence`, `where`, and `when`, and can be very easily assembled from data frames or other data formats.