#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Response curves])
#show: usecase

The purpose of this vignette is to show how to generate explanations from `SDeMo` models, using partial responses, partial dependence plots, and Shapley values.

Let's grab the demonstration data, and feed them to a simple multi-layer perceptron:

```julia
model = SDM(RawData, NeuralNetwork, SDeMo.__demodata()...)
variables!(model, ForwardSelection; included = [1, 12])
```

The purpose of response curves is to evaluate how the model prediction responds to a change in the features.

= Partial responses

Partial responses work by setting the value of all variables to their average value, and then varying the value of the variable of interest on a given range of values. It allows to examine how the model is reacting to a change in a focal variable, in the context of the average value of all other variables.

```julia
px, py = explainmodel(PartialResponse, model, 1; threshold = false);
```

The order of arguments is always the type of response, then the model, then the variable(s). Note that we use `threshold=false` to make sure that we look at the score that is returned by the classifier, and not the thresholded version (i.e. presence/absence). When called with no arguments, the `explainmodel` function will evaluate at each unique value of the predictor variable.

```julia
#| label: "fig-resp-partial-1"
#| fig-device-format: "png"
#| fig-caption: "Partial response with all values in the feature."
f = Figure()
ax = Axis(f[1, 1]; xlabel = "BIO1", ylabel = "Partial response")
lines!(ax, px, py; color = :black)
current_figure()
```

Alternatively, we can set the number of equally spaced steps to use:

```julia
px, py = explainmodel(PartialResponse, model, 1, 15; threshold = false);
```

This is often a lot more efficient than looking at all unique values, especially for very large datasets.

```julia
#| label: "fig-resp-partial-2"
#| fig-device-format: "png"
#| fig-caption: "Partial response with equally spaced values over the range of the feature."
f = Figure()
ax = Axis(f[1, 1]; xlabel = "BIO1", ylabel = "Partial response")
scatter!(ax, px, py; color = :black, marker = :rect)
current_figure()
```

Instead of the number of equally spaced sampled, we can simply pass a collection of numerical values, at which the partial response will be evaluated.

Response variables work over pairs of variables:

```julia
vars = (variables(model)[1], variables(model)[2])
px, py, pz = explainmodel(PartialResponse, model, vars, 40; threshold = false);
```

This is particularly useful to evaluate the response of the model to two variables at once.

```julia
#| label: "fig-resp-partial-surface"
#| fig-device-format: "png"
#| fig-caption: "Partial response over two variables."
f = Figure()
ax = Axis(
    f[1, 1];
    xlabel = "BIO$(variables(model)[1])",
    ylabel = "BIO$(variables(model)[2])",
)
cm = contourf!(px, py, pz; colormap = Reverse(:batlowW), colorrange = (0, 1))
Colorbar(f[1, 2], cm)
current_figure()
```

Inflated partial responses replace the average value by other values drawn at random from the pool of existing variables:

```julia
px, py = explainmodel(PartialResponse, model, 1, 10; inflated = true, threshold = false);
```

We do not expect that the inflated partial responses will be very smooth or nively behaved, as they can represent predictions over parts of the parameter space that do not exist.

```julia
#| label: "fig-resp-partial-inflated"
#| fig-device-format: "png"
#| fig-caption: "Inflated partial responses."
f = Figure()
ax = Axis(f[1, 1])
px, py = explainmodel(PartialResponse, model, 1, 25; inflated = false, threshold = false)
for i in 1:300
    ix, iy = explainmodel(PartialResponse, model, 1, 25; inflated = true, threshold = false)
    lines!(ax, ix, iy; color = (:grey, 0.2))
end
lines!(ax, px, py; color = :black, linewidth = 4)
current_figure()
```

We do not advise relying on partial responses too much, as the tools we introduce in the next sections are usually more informative.

= Partial dependence and related approaches

This section covers CP plots, ICE plots, and finally PDPs. These are covered together, as they are all built upon CP plots.

== Ceteris paribus

CP (_ceteris paribus_) plots are for a single instance by keeping non focal variables and then replace by all values of the focal variable(s). The CP plot explanation requires an additional argument, which is the position of the instance at which the response must be evaluated. The order of arguments is the model, then the variable, then the instance.

```julia
px, py = explainmodel(CeterisParibus, model, 1, 1, 30; threshold = false);
```

This gives the following plot for the first training instance.

```julia
#| label: "fig-resp-cp"
#| fig-device-format: "png"
#| fig-caption: "Ceteris paribus plot for the first training instance."
f = Figure()
ax = Axis(f[1, 1]; xlabel = "BIO1", ylabel = "Partial response")
scatter!(
    ax,
    [features(model, 1)[1]],
    [predict(model; threshold = false)[1]];
    color = :black,
)
lines!(ax, px, py; color = :black)
current_figure()
```

Like `PartialResponse`, we can generate the CP plot for several variables at once:

```julia
px, py, pz = explainmodel(CeterisParibus, model, vars, 1, 20; threshold = false);
```

Note that this is _very_ different from @fig-resp-partial-surface, which is the model-level partial response, whereas @fig-resp-cp-surface shows how the prediction for a single instance would change.

```julia
#| label: "fig-resp-cp-surface"
#| fig-device-format: "png"
#| fig-caption: "Ceteris paribus plot for the first training instance."
f = Figure()
ax = Axis(
    f[1, 1];
    xlabel = "BIO$(variables(model)[1])",
    ylabel = "BIO$(variables(model)[2])",
)
cm = contourf!(px, py, pz; colormap = Reverse(:batlowW), colorrange = (0, 1))
Colorbar(f[1, 2], cm)
current_figure()
```

== Individual conditional expectations

The ICE plot is quite simply all of the CP plots at the same time. Here, instances that are positive in the training data are in purple.

```julia
#| label: "fig-resp-ice"
#| fig-device-format: "png"
#| fig-caption: "ICE plot for the entire dataset."
f = Figure()
ax = Axis(f[1, 1]; xlabel = "BIO1", ylabel = "Partial response")
for (i, l) in enumerate(labels(model))
    col = l ? :purple : :grey50
    lab = l ? "Presences" : "Absences"
    lines!(
        ax,
        explainmodel(CeterisParibus, model, 1, i, 50; threshold = false)...;
        color = col,
        alpha = 0.1,
    )
end
tightlimits!(ax)
current_figure()
```

ICE plots are usually a mess, because they compare training instances that differ, very fundamentally, in both the value of the feature _and_ the model score. In @fig-resp-ice-partial, we show the same information, but only in a 1 degree window around each value.


```julia
#| label: "fig-resp-ice-partial"
#| fig-device-format: "png"
#| fig-caption: "ICE plot for the entire dataset."
f = Figure()
ax = Axis(f[1, 1]; xlabel = "BIO1", ylabel = "Partial response")
for (i, l) in enumerate(labels(model))
    col = l ? :purple : :grey50
    lab = l ? "Presences" : "Absences"
    f0 = instance(model, i; strict=false)[1]
    r = collect(LinRange(f0-0.5, f0+0.5, 10))
    x, y = explainmodel(CeterisParibus, model, 1, i, r; threshold = false)
    lines!(
        ax,
        x, y;
        color = col,
        alpha = 0.2,
    )
end
tightlimits!(ax)
current_figure()
```

== Partial dependence

The partial dependence plot is the average of all CP plots, and can also be used with `featureimportance`.

```julia
px, py = explainmodel(PartialDependence, model, 1, 100; threshold = false);
```

This is presented in @fig-resp-pdp.

```julia
#| label: "fig-resp-pdp"
#| fig-device-format: "png"
#| fig-caption: "PDP for the entire dataset."
f = Figure()
ax = Axis(f[1, 1]; xlabel = "BIO1", ylabel = "Partial dependence")
lines!(ax, px, py; color = :black)
ylims!(ax, (0, 1))
tightlimits!(ax)
current_figure()
```

Note that we can also limit the PDP to some instances. For example, we can look at how only the presences react:

```julia
px, py = explainmodel(
  PartialDependence, model, 1, 100;
  threshold = false,
  instances = findall(labels(model))
);
```

This is presented in @fig-resp-pdp-presences.

```julia
#| label: "fig-resp-pdp-presences"
#| fig-device-format: "png"
#| fig-caption: "PDP for the presences only."
f = Figure()
ax = Axis(f[1, 1]; xlabel = "BIO1", ylabel = "Partial dependence")
lines!(ax, px, py; color = :black)
ylims!(ax, (0, 1))
tightlimits!(ax)
current_figure()
```

PDP can also be generated for two variables:

```julia
px, py, pz = explainmodel(PartialDependence, model, vars, 100; threshold = false);
```

This is presented in @fig-resp-pdp-surface. Note that this accounts for the variability across instances, and therefore is very different from @fig-resp-partial-surface and @fig-resp-cp-surface.

```julia
#| label: "fig-resp-pdp-surface"
#| fig-device-format: "png"
#| fig-caption: "Ceteris paribus plot for the first training instance."
f = Figure()
ax = Axis(
    f[1, 1];
    xlabel = "BIO$(variables(model)[1])",
    ylabel = "BIO$(variables(model)[2])",
)
cm = contourf!(px, py, pz; colormap = Reverse(:batlowW), colorrange = (0, 1))
Colorbar(f[1, 2], cm)
current_figure()
```

= Shapley values

We can perform the (MCMC version of) Shapley values measurement, using `ShapleyMC` as the first argument to explainmodel. For example, we can check how much the prediction for the third instance was shifted by the value of the first variable:

```julia
feat, inst = 1, 3
explainmodel(ShapleyMC, model, feat, inst)
```

The results are returned as a pair with the feature value and its effect relative to the average prediction. We can also produce a figure that looks like the partial response curve, by showing the effect of a variable on each training instance:

```julia
#| label: "fig-resp-shapley"
#| fig-device-format: "png"
#| fig-caption: "Effect of the temperature on the prediction, expressed relatively to the average."
f = Figure()
ax = Axis(f[1, 1]; xlabel = "BIO1", ylabel = "Effect on the average prediction")
scatter!(ax, explainmodel(ShapleyMC, model, 1; threshold = false)...; color = :black)
current_figure()
```

By contrast to the other methods, Shapley values are extremely local, and account for all other features for a point. To facilitate the comparison with other approaches, it may be useful to add the average prediction of the model (on the training dataset). In @fig-resp-shapley-curve, we overlap the Shapley values on top of the partial dependence curve, and also show the prediction made for each point.

```julia
#| label: "fig-resp-shapley-curve"
#| fig-device-format: "png"
#| fig-caption: "Effect of the temperature on the prediction, expressed relatively to the average."
import Statistics
f = Figure()
ax = Axis(f[1, 1]; xlabel = "BIO1", ylabel = "Response")
sx, sy = explainmodel(ShapleyMC, model, 1; threshold = false)
sy .+= Statistics.mean(predict(model; threshold = false))
cb = scatter!(ax, sx, sy; color = predict(model; threshold=false), colormap=Reverse(:batlow), colorrange = (0, 1))
lines!(
    ax,
    explainmodel(PartialDependence, model, 1, 50; threshold = false)...;
    color=:black,
    label = "Partial dependence curve",
)
axislegend(ax; position=:lb)
Colorbar(f[1,2], cb)
current_figure()
```
