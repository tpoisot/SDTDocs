#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Natural Earth])
#show: usecase.with(
  related: ("NaturalEarth", "Lakes", "Land", "Countries", "Oceans", "ParksAndProtected"),
)

The `NaturalEarth` provider #cite(<kels10intro>) offers acces to many of the #link("https://www.naturalearthdata.com/")[Natural Earth data] polygon datasets.

Most of the `NaturalEarth` datasets take a `resolution` argument which can be `10`, `50`, or `110`, and represents the resolution of the shapes in meters.

= Landmass

This is the limits of land. It can be used fairly reliably as these have been mostly unchanged in recent memory.

= Countries

The country dataset may be outdated by this point, especially in for contested areas. The `ESRI` provider has a more recently updated dataset, which also pinpoints infranational contested areas.

= ParksAndProtected

Parks and protected areas are only available at a 10m resolution (`resolution=10`).

= Lakes

Lakes are split by `Type` in addition as being split by names.
