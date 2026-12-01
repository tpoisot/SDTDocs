#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#show: usecase.with(
  name: [Cross-validation],
  id: <cross-validation>,
  related: (
    "crossvalidate",
    "ConfusionMatrix",
    "leaveoneout",
    "montercarlo",
    "kfold",
    "holdout",
    "coinflip",
    "noskill",
  ),
)

The purpose of this vignette is to show how to train and cross-validate `SDeMo` models.

```julia
using SpeciesDistributionToolkit
const SDT = SpeciesDistributionToolkit
using PrettyTables
```

We will work on the demo data from `SDeMo`:

```julia
X, y, C = SDeMo.__demodata()
```

We will limit the model to two variables for the sake of illustration. We will train a simple decision tree with two variables:

```julia
model = SDM(RawData, DecisionTree, X, y)
variables!(sdm, [1, 12])
```

= Splitting the dataset

The cross-validation of a model requires a series of training/validation indices, and there are several convenience functions implemented:

```julia
folds = kfold(mode);
```

#calepin.elements.callout(kind: "note", title: [Stratification])[
  By default, the sets of testing and training indices will always be stratified, so that they have the same prevalence. This is also true when using bagging for homogeneous ensemble models.
]

We can cross-validate this model with:

```julia
cv = crossvalidate(model, folds);
```

#calepin.elements.callout(kind: "note", title: [Cross-validation results])[
  The `crossvalidate` function will always return a tuple, with two fields: `training` and `validation`. Each of these fields have a `Vector` of `ConfusionMatrix`, each of which is associated to the folds that were specified when splitting the dataset.
]

= Measuring the performance

We can get the average of a specific performance measure directly:

```julia
mcc(cv.validation)
```

But we can also dispatch on these entries, so that we get the value for each cross-validation run:

```julia
extrema(mcc.(cv.training))
```

`SDeMo` has methods for the most common measures on a confusion matrix. For example, the true-skill statistic is:

```julia
trueskill(cv.training)
```

= Comparing to null classifiers

```julia
measures = [mcc, ppv, npv, plr, nlr]
cvresult = [measure(set) for measure in measures, set in cv]
nullresult = [measure(null(sdm)) for measure in measures, null in [coinflip, noskill]]
pretty_table(
    hcat(string.(measures), hcat(cvresult, nullresult));
    alignment = [:l, :c, :c, :c, :c],
    backend = :markdown,
    column_labels = ["Measure", "Validation", "Training", "Coin-flip", "No-skill"],
    formatters = [fmt__printf("%5.3f", [2, 3, 4, 5])],
)
```

= Training the final model

Note that `crossvalidate` does not train the model. The point of `crossvalidate` is to decide whether the model should be trained. If the performance is good enough, training the model with all data is done with:

```julia
train!(sdm)
```

Training the model will automatically optimize the threshold, using the MCC as a measure of optimal predictive ability. If you want to optimize the threshold using cross-validation, there is a specific method for that:

```julia
threshold!(sdm, folds; optimality = mcc)
```

It works by finding the value of the threshold that optimizes the average performance across folds, and can be used with any measure of performance you want to optimize.
