#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [geoBoundaries])
#show: usecase.with(
  related: ("GeoBoundaries", "Countries"),
)

The `GeoBoundaries` provider #cite(<runf20geobo>) offers acces to country and lower-level administrative areas. This is a more reliable alternative to `GADM`, but with less metadata than `ESRI`.

This provider takes a `level` keyword (from `0` to `5`, where `0` is the country-level data), a `country` keyword (three-letter ISO country code), and `simplified` (default to `false`) to retrieve a smaller file.

= Countries

`Countries` (and their nested internal areas) are the only data type supported by `GeoBoundaries`.
