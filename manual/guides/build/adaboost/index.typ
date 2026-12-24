#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Adaptive boosting])
#show: usecase.with(
  related: (
    "AdaBoost",
    "DecisionTree",
  ),
)

Models can be used with the `AdaBoost` meta-heuristic:

```julia
X, y, c = SDeMo.__demodata()
tree = SDM(PCATransform, DecisionTree, X, y, c)
forest = AdaBoost(tree, 70)
```

We can train this model just like any other:

```julia
train!(forest)
```

It is a good idea to inspect the weights over the training epochs:

```julia
#| fig-device-format: "png"
f = Figure()
ax = Axis(f[1,1]; xlabel="Training epoch", ylabel="Cumulative weight")
scatterlines!(ax, cumsum(forest.weights))
current_figure()
```

Models declared with `AdaBoost` can be cross-validated:

```julia
cv = crossvalidate(forest, kfold(tree))
"""
MCC (valid.)   = $(mcc(cv.validation))
MCC (training) = $(mcc(cv.training))
""" |> println
```

Note that `AdaBoost` models _tend_ to shrink their predictions around 0.5, so it
is a good idea to calibrate them if the interpretation of the model score is
particularly important.
