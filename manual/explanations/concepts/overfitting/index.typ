#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [SDMs and overfitting])
#show: usecase

In this page, we will discuss reasons why SDMs are likely to either over or
under-fit, and what we can do to prevent it. These are very generic
recommendations, and they do not need to be applied to every model.

The number one thing we want to check is that the generalization gap is not too
broad, which is usually measured through cross-validation. If the performance on
the validation data is _equivalent_ to the performance on the training data, we
should be in the clear. A more in-depth investigation would be to check that
across multiple cross-validation folds, the generalization gap is consistent.

For models with many training epochs (_e.g._ `NeuralNetwork`), it is also
important to look at the training history, although we implement early stopping
as much as possible.

= Why are SDMs prone to over-fitting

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

We can illustrate this with a fairly extreme case, where we use a decision tree that can grow a lot more complex than it should:

```julia
#| results: "hidden"
model = SDM(RawData, DecisionTree, SDeMo.__demodata()...)
hyperparameters!(classifier(model), :maxdepth, 9)
hyperparameters!(classifier(model), :maxnodes, 2^9)
f = kfold(model)
CV = crossvalidate(model, f)
```

We can check that the performance of this model is high on the training datasets:

```julia
mcc(CV.training)
```

But this model will also lose quite a lot of performance when predicting on the
validation data, which suggests low ability to generalize:

```julia
extrema(mcc.(CV.validation) - mcc.(CV.training))
```

This is a good sign that our predictions will be less robust than they should. If we constrain the number of nodes to be a lot more reasonable, we would see a slight decrease in performance on the training data, but a more acceptable generalization gap.

= Why are SDMs prone to under-fitting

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

= The importance of learning curves

= Strong and weak learnability in species distribution
