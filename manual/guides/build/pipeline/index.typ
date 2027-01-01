#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Model building pipeline])
#show: usecase.with(
  related: (
    "SDM",
    "labels",
    "features"
  ),
)

The purpose of this vignette is to present the ways to train and predict with a model. This is not a complete overview of the features of the package, but rather a compendium of the ways to declare, train, and predict with a model. These steps are only a small (but crucial!) part of building a model, a process which we approximate in the following flowchart:


#raw(
  read("/manual/guides/build/pipeline/overview.d2"),
  block: true,
  lang: "d2"
)

= Input data

Models require two sources of information to be trained. First, the features (a
matrix of predictors); second, the labels (a vector of boolean values
representing the presence of the species). Thankfully, the package is built so
that we can get at this information through different ways, and these are
notably:

- a vector of spatial layers for the features, and two layers with boolean values for the presences and absences

- a vector of spatial layers for the features, and a collection of occurrences for the presences and absences

In addition, models can have geospatial information about the occurrences. A lot of vignettes will use a demonstration dataset which contains all three:

```julia
X, y, c = SDeMo.__demodata();
```

= Components of a model

All models have three steps: the data transformation, the classifier, and the
threshold. These are trained in sequence. The data transformation step is done
in a way that avoids data leakage, which means that it is only trained on values
that are accessible to the model at the time where it is trained.

The classifier is the algorithm used to transform the input values (possibly
transformed) into a quantitative score. This score is then compared to the
threshold, in order to return a yes/no answer.

The syntax to build a model is always the transformer, the classifier, and then the input variables:

```julia
model = SDM(ZScore, NaiveBayes, X, y, c)
```

When constructing a model from layers and occurrences, the coordinates of the instances will be added automatically. Having coordinates is useful to plot models. We can check whether this model is georeferenced:

```julia
isgeoreferenced(model)
```

And whether it is trained:

```julia
istrained(model)
```

= Training a model

A model will by default train using all its available information.

```julia
train!(model)
istrained(model)
```

It is possible to specify which instances are used for training. Generally
speaking, this is useful for cross-validation, and the function for
cross-validation will take care of this automatically.

= Thresholded v. unthresholded predictions

A model can be used to make a prediction with no argument, in which case it will
predict on its entire training set. For example, we can look at the first ten
predictions:

```julia
predict(model)[1:10]
```

The `predict` function can also take a vector (prediction for a single
instance), or a matrix. Finally, it can also take a vector of spatial
information. The `predict` function takes a `threshold` keyword argument, which
defaults to `true`. When it is `false`, the function will return the score that
is coming directly from the classifier. For example, we can get the score
associated to the second training instance:

```julia
predict(model, X[:,2]; threshold=false)
```

Note that we can access the data from the model with the `labels` and `features` functions.

As an alternative, the model is also its own prediction function. We can
accomplish the same goal as the previous code block with:

```julia
model(X[:,2]; threshold=false)
```

This is a shorthand we will use a in a few cases in the vignettes, and which we
find very convenient. It works for all models, including ensembles and boosted
models.

= Modifying a model

The components of a model can be changed in real time.

#calepin.elements.callout(kind: "note", title: [But...])[
  It may be better to declare a new model. One case in which rapidly changing the classifier or transformer is useful is when trying different combinations in order to get the best fit.
]

For example, we can move away from naive Bayes and use logistic regression:

```julia
classifier!(model, Logistic)
```

Note that this marked the model as untrained:

```julia
istrained(model)
```
