#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [EarthEnv])
#show: usecase.with(related: ("EarthEnv", ))

The `EarthEnv` provider offers acces to several data types.

#calepin.elements.callout(kind: "important", title: [Broken website])[
  The `EarthEnv` dataset is currently not accessible, as their website uses a very aggressive cloudflare protection, preventing any download except through a browser. The same dataset is accessible through #link("/manual/tutorials/worked-examples/landcover-consensus.html")[a STAC catalogue], as detailed in the landcover consensus vignette.
]

= Land cover data

= Habitat complexity

= Topography data