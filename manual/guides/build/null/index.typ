#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Null classifiers])
#show: usecase.with(
  related: (
    "noskill",
    "coinflip",
    "constantpositive",
    "constantnegative",
  ),
)

In order to generate a baseline expectation for the performance of a model, it
is a good idea to look at the performance of null classifiers. These classifiers
return the adjacency matrix that would be obtained by a model that has some
pre-specified behaviors. The most informative is the no-skill classifier, which
predicts based on the prevalence of the positive class:

```julia
model = SDM(RawData, NaiveBayes, SDeMo.__demodata()...)
noskill(model)
```

Another related model is `coinflip`, where the prevalence class is known, but
each class are predicted with equal probability (of one half):

```julia
coinflip(model)
```

Finally, we can also benchmark models against the constant positive (always predicts the positive class) or constant negative (always predicts the negative class) classifiers:

```julia
constantpositive(model)
```

```julia
constantnegative(model)
```

The null classifiers can all be constructed from any vector of `Bool` values as
well, if you want to setup a baseline for training data before they are put in a
model.
