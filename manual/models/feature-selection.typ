#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#show: usecase.with(
  name: [Feature selection],
  id: <feature-selection>,
  related: (
    "VariableSelectionStrategy",
    "ForwardSelection",
    "BackwardSelection",
    "AllVariables",
    "StrictVarianceInflationFactor",
    "VarianceInflationFactor",
    "variables!",
  ),
)

The purpose of this vignette is to show how to select variables from `SDeMo` models.

```julia
using SpeciesDistributionToolkit
const SDT = SpeciesDistributionToolkit
```

We will work on the demo data from SDT

```julia
X, y, C = SDeMo.__demodata();
```

Full set of bioclim variables

```julia
model = SDM(RawData, DecisionTree, X, y)
```

Variable selections proceeds (in most cases) through cross-validation, so we can pick an appropriate splitting scheme for our data (here, 10 random holdout sets):

```julia
folds = montecarlo(model; n = 10);
```

#calepin.elements.callout(kind: "note", title: [Re-training])[
  Variable selection will retrain the model at the end of the process, so it can be used directly.
]

We can apply different variable selection steps, the first of which is stepwise variance inflation factor:

```julia
variables!(model, StrictVarianceInflationFactor{5.0})
variables(model)
```

#calepin.elements.callout(kind: "note", title: [Feature importance])[
  See also the vignette on measuring feature importance, which introduces different methods to identify the most important features in a model.
]

Note that the models will not _lose_ any variables when using variable selections: variables will simply be marked as "not in use". In order to return to the entire model, we simply call the `AllVariables` selection technique:

```julia
variables!(model, AllVariables)
```

We can now proceed with another variable selection technique. Both `ForwardSelection` and `BackwardSelection` can use an `included` argument, which will constrain the inclusion of specific variables.

```julia
variables!(model, ForwardSelection, folds; included = [1, 12])
variables(model)
```

Note that there is a keyword, `verbose`, which can be used to print the progress of variable selection. All methods using stepwise selection perform cross-validation and optimize the MCC by default.
