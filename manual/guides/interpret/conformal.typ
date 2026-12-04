#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [Conformal prediction])
#show: usecase.with(
  related: (
    "Conformal",
    "risklevel",
    "risklevel!",
  ),
)

The purpose of this vignette is to show how we can detect which predictions are uncertain, using conformal prediction.

```julia
using SpeciesDistributionToolkit
```

= Setting up a model

We will work on the demo data from `SDeMo`:

```julia
sdm = SDM(PCATransform, NaiveBayes, SDeMo.__demodata()...)
variables!(sdm, ForwardSelection)
```

= Training a conformal predictor

We are now going to set-up a conformal predictor with a risk level of α = 0.05:

```julia
cp = Conformal(0.05)
```

We now train this conformal predictor, using Mondrian conformal prediction #cite(<bost21mondr>), where the positive and negative classes thresholds are estimated differently.

```julia
train!(cp, sdm; mondrian = true)
```

#calepin.elements.callout(kind: "important", title: [Why is Mondrian the default?])[
  Essentially, this is because we do not really trust absence data when they are generated with pseudo-absences. Therefore, it is important to have an estimation of uncertainty that reflects the fact that the two classes are really distinct. For more, see #cite(<pois26confo>, form: "prose").
]

= Applying a conformal predictor

The conformal prediction is applied on the unthresholded model prediction:

```julia
pred = predict(sdm; threshold = false)
sets = predict(cp, pred)
first(sets)
```

A conformal prediction is a `Set` with Boolean values. Identifying which predictions are uncertain is the same as finding elements with the set `Set([true, false])`:

```julia
n_uncertain = count(isequal(Set([true, false])), sets)
n_uncertain / length(pred)
```
