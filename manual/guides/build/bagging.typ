#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Bagging])
#show: usecase.with(
  related: (
    "Bagging",
    "outofbag",
    "bagfeatures!",
  ),
)

Models can be aggregated into homogeneous ensembles, by using them as arguments to the `Bagging` function.

```julia
X, y, c = SDeMo.__demodata()
tree = SDM(PCATransform, DecisionTree, X, y, c)
forest = Bagging(tree, 50)
```

We can also set each component model to use a different set of features:

```julia
bagfeatures!(forest)
```

And we can now train this model:

```julia
train!(forest)
```

Note that the bagged models support the `isgeoreferenced` and `istrained` functions.

The prediction for bagged models takes another keyword argument, `consensus`, which is a function that, when called on a vector (the output of each model), will return a single value. For example, we can measure how many models agreed that the first training instance is a presence:

```julia
predict(forest, X[:,1]; consensus=sum)
```

A particularly useful consensus function is `majority`, which will return the outcome of a majority consensus:

```julia
predict(forest, X[:,1]; consensus=majority)
```

When predicting without the threshold, this approach can be used to measure the variability of the different models:

```julia
predict(forest, X[:,1]; threshold=false, consensus=iqr)
```

Note that with bagged models, we can report the out of bag confusion matrix:

```julia
outofbag(forest)
```

This allows rapid measurment of, for example, the out of bag error:

```julia
1.0 - accuracy(outofbag(forest))
```