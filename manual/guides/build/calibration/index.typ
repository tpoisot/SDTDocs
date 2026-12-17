#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Calibration])
#show: usecase.with(
  related: (
    "calibrate",
  ),
)

The purpose of this vignette is to show how to calibrate the results of an SDM.

```julia
model = SDM(PCATransform, NeuralNetwork, SDeMo.__demodata()...)
variables!(model, ForwardSelection)
```

The distribution of model scores is given in @fig-calibration-histogram.

```julia
#| label: "fig-calibration-histogram"
#| fig-device-format: "png"
#| fig-caption: "Distribution of the scores from the model before calibration. Note that the scores are mostly concentrated around values close to 0 and close to 1."
f = Figure()
ax = Axis(f[1, 1])
hist!(ax, predict(model; threshold = false))
current_figure()
```

To figure out whether these are close to actual probabilities, we can look at the reliability curve, which we get through the `reliability` function.

```julia
#| label: "fig-calibration-reliability"
#| fig-device-format: "png"
#| fig-caption: "Reliability of the un-calibrated model."
f = Figure()
ax = Axis(f[1, 1])
lines!(ax, [0, 1], [0, 1]; color = :grey, linestyle = :dash)
scatter!(ax, reliability(model; bins = 15)...; color = :red)
current_figure()
```

The reliability curve in @fig-calibration-reliability is not too bad, but also not perfect. To be a little more quantitative, we can look at the Brier score:

```julia
brier(predict(model; threshold=false), labels(model))
```

This is a low value (lower Brier score is better), and we will see if we can bring the model to a better approximation of probabilities. A very effective method is isotonic calibration, which we evaluate using the PAVA algorithm:

```julia
C = calibrate(IsotonicCalibration, model);
```

We can now look at the updated reliability curve in @fig-calibration-isotonic.

```julia
#| label: "fig-calibration-isotonic"
#| fig-device-format: "png"
#| fig-caption: "Reliability of the un-calibrated model."
f = Figure()
x = LinRange(0.0, 1.0, 50)
ax = Axis(f[1, 1])
lines!(ax, [0, 1], [0, 1]; color = :grey, linestyle = :dash)
scatter!(ax, reliability(model; bins = 15, link = correct(C))...; color = :red)
current_figure()
```

This is the updated Brier score. Note that we can turn the calibration output (here `C`) into a function by passing it to `correct`:

```julia
brier(correct(C).(predict(model; threshold=false)), labels(model))
```

Calibration can take any arbitrary instances, so we can use bootstrap to smooth out the isotonic calibration:

```julia
samples = first.(bootstrap(model))
C = [calibrate(IsotonicCalibration, model; samples = s) for s in samples]
brier(correct(C).(predict(model; threshold=false)), labels(model))
```

This introduces as important nuance: the `correct` function can take a `Vector` of calibration results, in order to average out the predictions.

The relationship between the model scores and the estimated probabilities is given in @fig-calibration-corrected.

```julia
#| label: "fig-calibration-corrected"
#| fig-device-format: "png"
#| fig-caption: "Relationship between model scores and probabilities."
y_hat = sort(predict(model; threshold=false))
f = Figure()
ax = Axis(f[1, 1]; xlabel="Model score", ylabel="P(species)")
lines!(ax, [0, 1], [0, 1]; color = :grey, linestyle = :dash)
lines!(y_hat, correct(C).(y_hat), color=:black)
tightlimits!(ax)
current_figure()
```

The `PlattCalibration` is also an option for calibration, when the relationship between probabilities and model scores is roughly logistic.