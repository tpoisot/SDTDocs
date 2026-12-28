#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [SDMs and overfitting])
#show: usecase
#let jl = calepin.inline.with("julia")

In this page, we will discuss reasons why SDMs are likely to either over or
under-fit, and what we can do to prevent it. These are very generic
recommendations, and they do not need to be applied to every model.

```julia
#| echo: false
#| results: "hidden"
import PrettyTables
#polygon = getpolygon(PolygonData(OpenStreetMap, Places); place = "Corsica")
#L = Vector{SDMLayer{Float32}}(RasterData(CHELSA2, BioClim), polygon)
#mask!(L, polygon)
```

The number one thing we want to check is that the generalization gap is not too
broad, which is usually measured through cross-validation. If the performance on
the validation data is _equivalent_ to the performance on the training data, we
should be in the clear. A more in-depth investigation would be to check that
across multiple cross-validation folds, the generalization gap is consistent.

For models with many training epochs (_e.g._ `NeuralNetwork`), it is also
important to look at the training history, although we implement early stopping
as much as possible. Even models without many training epochs have built-in
mechanisms to protect against over-fitting as much as possible. They may not
always succeed, and in particular it may be possible to pick hyper-parameters
that lead to overfitting, but the defaults for all classifiers have been picked
to limit the risks of egregious overfitting.

#calepin.elements.callout(kind: "tip", title: [Code for this page])[
  In order to keep the focus on the concepts, this page is presented _without_
  its code. You can download it from the button at the very top of the page.
]

= Why SDMs are prone to over-fitting

The _consequence_ of over-fitting in a loss of the ability to generalize when
predicting on new data. The _cause_ of overfitting is almost always too many
parameters given the number of training instances. This is an issue for SDMs
where the volume of observations is typically modest. For most models, the
number of parameters will scale with the number of variables.

SDMs are also prone to over-fitting because some of the points in the training
data are likely to be outliers (in geographical space, maybe, but more
importantly in the space of variables). If these outliers are many, and they all
outly in different ways, this can create situations where the models will have
enough free parameters that they will start overfitting.

We can illustrate this risk by training a decision tree with much more nodes
than is reasonable ($2^9$). This tree is deep enough to create nodes with very
high purity, and so it should reach a very high performance on the training
data; but because it over-fits the training data, the performance on validation
data should be significantly lower.

```julia
#| echo: false
#| results: "hidden"
model = SDM(RawData, DecisionTree, SDeMo.__demodata()...)
hyperparameters!(classifier(model), :maxdepth, 9)
hyperparameters!(classifier(model), :maxnodes, 2^9)
folds = kfold(model)
cv = crossvalidate(model, folds)
```

```julia
#| echo: false
#| results: "typst"
perf = ["MCC" => mcc, "PPV" => ppv, "NPV" => npv, "F₁" => f1]
M = [p.second(c) for c in (cv.training, cv.validation), p in perf]
PrettyTables.pretty_table(
    hcat(["Training", "Validation"], M);
    alignment = [:l, :c, :c, :c, :c],
    backend = :typst,
    column_labels = ["Dataset", first.(perf)...],
    formatters = [PrettyTables.fmt__printf("%4.2f", [2, 3, 4, 5])],
)
```

A situation like this should be cause for grave concern, as the performance
reached during training comes at a significant cost to the ability to
generalize: such a model would make degraded predictions on novel data.

= Why SDMs are prone to under-fitting

Data bad, ecology hard.

More constructively, the volume of data is often limited, and the strength of
the relationships between predictors and prediction is not always sufficient to
draw firm conclusions. Most of the processes that generate data (stochasticity,
observation, biology) are messy _and_ biased, and this is likely to compromise
the data quality in ways that are difficult to anticipate.

Underfitting is usually describing a situation where a model is too simple to
capture the actual relationship, but SDMs are likely to underfit for a slight
variation of this problem: at constant model complexity, it is very unlikely
that the full relationship is contained within the training data.

The usual underfitting diagnostic is that the performance on the training
dataset is low. What "low" means is left at the discretion of the modeller, but
it may be a good idea to decide _a priori_ on a minimal threshold for, for
example, the NPV and PPV that a model should reach on its training dataset.

We can simulate this situation by setting up a model with a weak learner (more
on this in a minute) and not enough information:

```julia
#| echo: false
#| results: "hidden"
model = SDM(RawData, BIOCLIM, SDeMo.__demodata()...)
variables!(model, [1])
folds = kfold(model)
cv = crossvalidate(model, folds)
```

```julia
#| echo: false
#| results: "typst"
perf = ["MCC" => mcc, "PPV" => ppv, "NPV" => npv, "F₁" => f1]
M = [p.second(c) for c in (cv.training, cv.validation), p in perf]
PrettyTables.pretty_table(
    hcat(["Training", "Validation"], M);
    alignment = [:l, :c, :c, :c, :c],
    backend = :typst,
    column_labels = ["Dataset", first.(perf)...],
    formatters = [PrettyTables.fmt__printf("%4.2f", [2, 3, 4, 5])],
)
```

The central piece of information here is not that the validation performance is
different from the training performance, but rather that the model performance
is low, and therefore presumably insufficient to draw any meaningful
conclusions.

Note that under-fitting may not be a bad thing on its own. An ensemble of
mediocre models, when used with _e.g._ boosting, can reach a much better
performance than we would think.

Another extremely important cause of under-fitting is to pick a model that is
not able to reproduce the relationship in the data. For example, a Gaussian NBC
model is _only_ able to capture Gaussian distribution of variables across the
positive and negative classes, and further assumes that the features are
non-interacting. If the actual relationship do not conform to this hypothesis,
this will impose a hard limit to the performance that this model can achieve.

= Strong and weak learnability in species distribution

In ML, a strong learner can achieve and arbitrarily low error with high
probability; conversely, a weak learner is only able to beat random guesses by
some arbitrary value. A weak learner can generally be turned into a stronger
learner by boosting #cite(<scha90stren>).

There are some advantages to working with weak learners: they avoid
over-fitting. For SDMs, where the risk of over-fitting due to low data volume,
over-dispersed observations, and biased sampling is high, weak learnability may
be a good thing. Sadly, although the usefulness of boosting algorithms for
habitat suitability models has been noted for quite a long time
#cite(<elit08worki>), this (in our opinion) important argument has been a little
neglected.

We can illustrate this with one of the weakest learners for SDMs: the BIOCLIM
model. Because it relies on empirical quantiles, and ignore all variables that
are not the most limiting ones, BIOCLIM usually dramatically underfits.

```julia
#| echo: false
#| results: "hidden"
model = SDM(RawData, BIOCLIM, SDeMo.__demodata()...)
folds = kfold(model)
cv = crossvalidate(model, folds)
```

A BIOCLIM model will typically reach a fairly mediocre performance, as we can
illustrate here:

```julia
#| echo: false
#| results: "typst"
perf = ["MCC" => mcc, "PPV" => ppv, "NPV" => npv, "F₁" => f1]
M = [p.second(c) for c in (cv.training, cv.validation), p in perf]
PrettyTables.pretty_table(
    hcat(["Training", "Validation"], M);
    alignment = [:l, :c, :c, :c, :c],
    backend = :typst,
    column_labels = ["Dataset", first.(perf)...],
    formatters = [PrettyTables.fmt__printf("%4.2f", [2, 3, 4, 5])],
)
```

This is actually a rather good prediction for a weak learner, but the question
is whether boosting would improve it. After using AdaBoost with 100 epochs, we
reach the following performance:

```julia
#| echo: false
#| results: "hidden"
boost = AdaBoost(model, 100)
train!(boost)
cv = crossvalidate(boost, folds)
```

```julia
#| echo: false
#| results: "typst"
perf = ["MCC" => mcc, "PPV" => ppv, "NPV" => npv, "F₁" => f1]
M = [p.second(c) for c in (cv.training, cv.validation), p in perf]
PrettyTables.pretty_table(
    hcat(["Training", "Validation"], M);
    alignment = [:l, :c, :c, :c, :c],
    backend = :typst,
    column_labels = ["Dataset", first.(perf)...],
    formatters = [PrettyTables.fmt__printf("%4.2f", [2, 3, 4, 5])],
)
```

This is a notable improvement, as the measures of performance are all going up,
but the gap between the training and performance data has not increased. This
suggests that, _for this hypothetical problem_, boosting is one way to turn a
weak learner into a comparatively stronger learner without resulting in
over-fitting.

There is no hierarchy of problems when misfitting a model. Under-fitting is bad
because the model is not learning enough; over-fitting is bad because the model
is learning too much. The goal of cross-validation is to adjust our
methodological until the model is _al dente_, which is to say that the
performance for training and validation are high _and_ equivalent.

= The importance of learning curves
