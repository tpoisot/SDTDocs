#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [PR and ROC curves])
#show: usecase.with(
  related: (
    "crossvalidate",
  ),
)

ROC curves are a mediocre way to evaluate a model (at best), but many reviewers will insist they be presented. This vignette will walk you through this painful process, but also show how to plot the vastly superior PR curve. You can't always get what you want.

We will work on the demo data from `SDeMo`:

```julia
model = SDM(PCATransform, Logistic, SDeMo.__demodata()...)
```

We can now set a series of points at which to evaluate the threshold. Because we are calling the cross-validation function, this will not retrain our model, and therefore it is safe to apply this method on an already trained model.

```julia
thresholds = LinRange(0.01, 0.99, 50)
folds = kfold(model)
cv = [crossvalidate(model, folds; thr = t) for t in thresholds];
```

The PR and ROC curves themselves are presented in @fig-pr-roc.

#calepin.chunk(
  label: "fig-pr-roc",
  fig-device-format: "png",
  fig-caption: [Comparison of model performance evaluation metrics averaged across all cross-validation folds. The receiver operating characteristic (ROC) curve (left) plots true positive rate against false positive rate across decision thresholds. The precision-recall (PR) curve (right) is often more informative for imbalanced datasets and displays precision against recall. Both curves indicate strong model performance with area under curve values approaching unity.],
  fig-alt-text: "Two side-by-side curves showing model performance: ROC curve on left and Precision-Recall curve on right",
)[
```julia
f = Figure()
ax =
    Axis(f[1, 1]; aspect = 1, xlabel = "False positive rate", ylabel = "True positive rate")
lines!(ax, [fpr(s.validation) for s in cv], [tpr(s.validation) for s in cv])
ax2 = Axis(f[1, 2]; aspect = 1, xlabel = "Precision", ylabel = "Recall")
lines!(
    ax2,
    [SDeMo.precision(s.validation) for s in cv],
    [SDeMo.recall(s.validation) for s in cv],
)
xlims!(ax, 0.0, 1.0)
ylims!(ax, 0.0, 1.0)
xlims!(ax2, 0.0, 1.0)
ylims!(ax2, 0.0, 1.0)
current_figure()
```
]

This is the curve averaged across all folds, but of course one can produce the curve for each fold separately, as in @fig-pr-roc-split.


#calepin.chunk(
  label: "fig-pr-roc-split",
  fig-device-format: "png",
  fig-caption: [Performance evaluation curves stratified by individual cross-validation folds to assess model stability across data partitions. Each grey line represents a single fold's ROC or PR curve, with the variation among lines indicating the consistency of model performance. The overlap and clustering of curves demonstrates robust performance across different training-validation splits.],
  fig-alt-text: "Side-by-side curves showing model performance across multiple cross-validation folds with grey lines for each fold",
)[
```julia
f = Figure()
ax =
    Axis(f[1, 1]; aspect = 1, xlabel = "False positive rate", ylabel = "True positive rate")
ax2 = Axis(f[1, 2]; aspect = 1, xlabel = "Precision", ylabel = "Recall")
for i in eachindex(folds)
  lines!(ax, [fpr(s.validation[i]) for s in cv], [tpr(s.validation[i]) for s in cv], color=:grey50)
  lines!(
      ax2,
      [SDeMo.precision(s.validation[i]) for s in cv],
      [SDeMo.recall(s.validation[i]) for s in cv],
      color=:grey50
  )
end
xlims!(ax, 0.0, 1.0)
ylims!(ax, 0.0, 1.0)
xlims!(ax2, 0.0, 1.0)
ylims!(ax2, 0.0, 1.0)
current_figure()
```
]
