#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [Counterfactuals])
#show: usecase.with(
  related: (
    "counterfactual",
  ),
)

The purpose of this vignette is to show how to generate counterfactual explanations from `SDeMo` models.

```julia
using SpeciesDistributionToolkit
using PrettyTables
```

We will work on the demo data:

```julia
sdm = SDM(RawData, NaiveBayes, SDeMo.__demodata()...)
variables!(sdm, [1, 12])
train!(sdm)
```

We will focus on generating a counterfactual input, i.e. a set of hypothetical inputs that lead the model to predicting the other outcome. Internally, candidate points are generated using the Nelder-Mead algorithm, which works well enough but is not compatible with categorical data.

We will pick one prediction to flip, and look at its predicted outcome:

```julia
inst = 6
outcome = predict(sdm)[inst]
```

Our target is expressed in terms of the score we want the counterfactual to reach (and not in terms of true/false, this is very important):

```julia
target = outcome ? 0.9threshold(sdm) : 1.1threshold(sdm)
```

#calepin.elements.callout(kind: "note", title: [Target as model scores])[
  It is important to express the target for the counterfactual as a model score, because the optimization problem that is solved during counterfactual generation is to bring the predicted score as close as possible to this value, with the least possible changes in the input variables. Therefore, if the target is 0 for a prediction that is 0.5, the changes to the input variables need to be very large, and the counterfactual explanations may not be quite as meaningful.
]

The actual counterfactual is generated with the following code -- note that we use `strict=false` for the `instance` function, so that we return the counterfactual feature matrix.

```julia
cf = [
    counterfactual(
        sdm,
        instance(sdm, inst; strict = false),
        target,
        200.0;
        threshold = false,
    ) for _ in 1:5
]
cf = hcat(cf...)
```

The last value (set to 200 here) is the learning rate, which usually needs to be tuned (and is _not_ the same thing as the learning rate for a machine learning model, so large values are fine). The input for the observation we are interested in, as well as five possible counterfactuals, are given in the following table:

```julia
#| results: "typst"
pretty_table(
    hcat(variables(sdm), instance(sdm, inst), cf[variables(sdm),:]);
    alignment = [:l, :c, :c, :c, :c, :c, :c],
    backend = :typst,
    column_labels = ["Variable", "Obs.", "C. 1", "C. 2", "C. 3", "C. 4", "C. 5"],
    formatters = [fmt__printf("%4.1f", [2, 3, 4, 5, 6]), fmt__printf("%d", [1])],
)
```

We can check the prediction that would be made on all the counterfactuals:

```julia
predict(sdm, cf)
```