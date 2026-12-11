#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Occurrence data from GBIF])
#show: usecase.with(
  related: (
    "GBIF.download",
    "taxon",
    "occurrences",
    "occurrences!",
  ),
)

The central way to  get occurrence data is to rely on the #link("https://www.gbif.org/")[Global Biodiversity Information Facility]. We support this approach through several mechanisms: downloading datasets (the recommended way), reading from local data, and using the streaming API.

= Downloading an existing dataset

*TBA*

= Using local data archives

*TBA*

= Using the API

*TBA*