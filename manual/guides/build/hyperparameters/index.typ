#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Hyper-parameters])
#show: usecase.with(
  related: (
    "hyperparameters",
    "hyperparameters!",
  ),
)

The purpose of this vignette is to show how the hyper-parameters of models are handled by `SDeMo`. We will work on the demo data from `SDeMo`, with a logistic regression:

```julia
model = SDM(PCATransform, Logistic, SDeMo.__demodata()...)
variables!(model, [1, 12])
```

The hyperparameters needs to be queried separately for the transformer and the classifier.

```julia
hyperparameters(transformer(model))
```

Most currently implemented data transformation steps do not have hyper-parameters, so the function will return `nothing`. On the other hands, most classifiers have specific parameters that can be changed.

```julia
hyperparameters(classifier(model))
```

If we want to turn off the interactions between variables while keeping the squared terms, we can use:

```julia
hyperparameters!(classifier(model), :interactions, :self)
train!(model)
```

#calepin.elements.callout(kind: "caution", title: [Accepted values])[
  There is currently no mechanism to check that the user-defined value for the hyper-parameters makes sense. They are documented for default models, and should also be documented for custom models. This may change in the future.
]

We can similarly tweak the learning rate η (lower is slower but more stable), the regularization parameter λ, and the number of epochs used for training. For example, if we want slower learning with more penalty for large parameters, we can write:

```julia
hyperparameters!(classifier(model), :interactions, :all)
hyperparameters!(classifier(model), :η, 1e-4)
hyperparameters!(classifier(model), :λ, 0.2)
hyperparameters!(classifier(model), :epochs, 10_000)
```

#calepin.elements.callout(kind: "important", title: [Model re-training])[
  Changing the hyper-parameters does not train or re-train the model, but it will mark the model as untrained (which we can check with `istrained`).
]
