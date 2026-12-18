#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Feature importance])
#show: usecase.with(related: ("featureimportance", ))

The purpose of this vignette is to show how to measure the importance of features in a model.

```julia
model = SDM(RawData, Logistic, SDeMo.__demodata()...)
variables!(model, ForwardSelection; included = [1, 12])
variables(model)
```

= Permutation importance

We will split the instances into a training and validation group using `holdout` – this will be useful to illustrate the permutation importance, which works best when applied to a dataset that was not used for model training.

```julia
train, test = holdout(model);
```

Splitting the dataset is important here, because there is a risk of wrongly evaluating the importance of features if the model overfits. The other two methods can be applied on a trained model without splitting, because they do not require to re-train the network.

There are several ways to perform this task, the first being by passing an array with the positions of training/testing instances:

```julia
featureimportance(PermutationImportance, model, 1, train, test)
```

The interpretation of this value depends on a few things, which are all set through keyword arguments. The first is the `optimality` measure – by default, this is the `mcc`. The second is whether is the importance is measured as a `ratio` (the default, `true`) or a difference.

#calepin.elements.callout(kind: "caution", title: [Ratio and differences])[
  The ratio is measured as permuted score over true score, and the difference as permuted score minus true score. For this reason, the interpretation must depend on whether a higher value of the measure is associated to a better performance of the model. For cross-entropy loss, lower values are best.
]

For example, we can measure the importance of the same variable as "how much it decreases the F₁ measure when the data are shuffled" with

```julia
featureimportance(
    PermutationImportance,
    model,
    1,
    train,
    test;
    optimality = f1,
    ratio = false,
)
```

We can also ask the importance for the model score (as opposed to the binary prediction):

```julia
featureimportance(
    PermutationImportance,
    model,
    1,
    train,
    test;
    optimality = crossentropyloss,
    threshold = false,
)
```

Because this value is larger than unity, this means that the loss when this feature is shuffled is larger than when the true values are used: it contributes positively to model performance.

Note that we can also get the feature importance on all the training data:

```julia
featureimportance(PermutationImportance, model, 1; optimality = mcc)
```

The feature importances are relative values, so it is a good idea to express them as a proportion of all the variables used in the model:

```julia
permfi = [
  1 - featureimportance(PermutationImportance, model, v; ratio=false)
  for v in variables(model)
]
permfi ./= sum(permfi)
```

= Partial dependence importance

We can also derive a measure of feature importance from the partial dependence plot of the model:

```julia
#| fig-device-format: "png"
import Statistics
f = Figure()
ax = Axis(f[1,1], xlabel="BIO1", ylabel="Effect")
vlines!(ax, features(model, 1), ymax=0.03, color=:grey70)
x, y = explainmodel(PartialDependence, model, 1, 50; threshold=false)
lines!(ax, x, y, color=:black)
hlines!(ax, Statistics.mean(y), linestyle=:dash, color=:grey60)
tightlimits!(ax)
ylims!(ax, 0, 1)
current_figure()
```

Essentially, the more each point is far away from the average of the partial dependence curve (indicated by a dashed line on the above figure), the more this feature is important.

Unlike with the permutation approach, this measure of feature importance does not take additional arguments. It can be applied without model re-training, as it measures importance on the model response.

```julia
partfi = [
    featureimportance(PartialDependence, model, v)
    for v in variables(model)
]
partfi ./= sum(partfi)
```

= Shapley values based importance

The `ShapleyMC` explanation can also be used to evaluate the importance of a feature:

```julia
featureimportance(ShapleyMC, model, 1)
```

This approach to feature importance is useful because it informs on the contribution of each feature to moving the prediction away from the average prediction.

```julia
shapfi = [
    featureimportance(ShapleyMC, model, v; threshold = false)
    for v in variables(model)
]
shapfi ./= sum(shapfi)
```
