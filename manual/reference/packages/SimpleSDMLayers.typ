#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [SimpleSDMLayers])
#show: usecase.with(document: true)

This page provides a list of the documentation of all functions exported by the `SimpleSDMLayers` package. Note that functions that are overloaded by another package, but first described here, are documented here.

```julia
#| echo: false
#| results: "typst"
#| results-location: "chunk"
using SpeciesDistributionToolkit.SimpleSDMLayers

all_names = sort(names(SimpleSDMLayers, all=true))
all_names = filter(x -> x != :SimpleSDMLayers, all_names)
all_names = filter(x -> x != :include, all_names)
all_names = filter(x -> x != :eval, all_names)
all_names = filter(x -> x != :meta, all_names)
exported_names = sort(names(SimpleSDMLayers, all=false))
exported_names = filter(x -> x != :SimpleSDMLayers, exported_names)
exported_names = filter(x -> x != :meta, exported_names)
private_names = setdiff(all_names, exported_names)
hidden = filter(n-> startswith("_")(string(n)), private_names)
not_hidden = filter(n-> !startswith("_")(string(n)), private_names)

println("= Public interface")

pkgdoc(exported_names)

println("= Private interface")

pkgdoc(not_hidden)

println("= Package internals")

pkgdoc(hidden)
```
