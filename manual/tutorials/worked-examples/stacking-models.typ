#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Stacking models])
#show: usecase

```d2
#| echo: false
vars: {
  d2-config: {
    layout-engine: tala
  }
}

gbif: "GBIF data" {
  tree: "Tree obs."
  bird: "Bird obs."
}

prediction: "Predictions" {
  tree: "P(tree)"
  bird: "P(bird)"
}

clim: "Climate data"
treemod: "Tree SDM"
birdmod: "Bird SDM"
clim -> treemod
gbif.tree -> treemod
treemod -> prediction.tree
prediction.tree -> birdmod
clim -> birdmod
gbif.bird -> birdmod
birdmod -> prediction.bird

```