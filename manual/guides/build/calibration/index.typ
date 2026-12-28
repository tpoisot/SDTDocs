#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Calibration])
#show: usecase.with(
  related: (
    "calibrate",
    "correct",
  ),
)

The purpose of this vignette is to show how to calibrate the results of an SDM.

```julia
model = SDM(PCATransform, NeuralNetwork, SDeMo.__demodata()...)
variables!(model, ForwardSelection)
```

The distribution of model scores is given as follows:

```julia
#| fig-device-format: "png"
f = Figure()
ax = Axis(f[1, 1])
hist!(ax, model(; threshold = false))
current_figure()
```

To figure out whether these are close to actual probabilities, we can look at
the reliability curve, which we get through the `reliability` function.

```julia
#| fig-device-format: "png"
f = Figure()
ax = Axis(f[1, 1])
lines!(ax, [0, 1], [0, 1]; color = :grey, linestyle = :dash)
scatter!(ax, reliability(model; bins = 15)...; color = :red)
current_figure()
```

The reliability curve is not too bad, but also not perfect. To be a little more
quantitative, we can look at the Brier score:

```julia
brier(model(; threshold=false), labels(model))
```

This is a low value (lower Brier score is better), and we will see if we can
bring the model to a better approximation of probabilities. A very effective
method is isotonic calibration, which we evaluate using the PAVA algorithm:

```julia
C = calibrate(IsotonicCalibration, model);
```

The output is a calibration object, which can be passed to `correct`, but also
used directly, as it is also a function. For example, the probability associated
to the predicted score of 0.3 is:

```julia
C(0.3)
```

We can now look at the updated reliability curve:

```julia
#| fig-device-format: "png"
f = Figure()
x = LinRange(0.0, 1.0, 50)
ax = Axis(f[1, 1])
lines!(ax, [0, 1], [0, 1]; color = :grey, linestyle = :dash)
scatter!(ax, reliability(model; bins = 15, link = C)...; color = :red)
current_figure()
```

This is the updated Brier score. Note that we can turn the calibration output (here `C`) into a function by passing it to `correct`:

```julia
brier(C.(model(; threshold=false)), labels(model))
```

Calibration can take any arbitrary instances, so we can use bootstrap to smooth out the isotonic calibration:

```julia
samples = first.(bootstrap(model))
C = [calibrate(IsotonicCalibration, model; samples = s) for s in samples]
brier(correct(C).(predict(model; threshold=false)), labels(model))
```

This introduces as important nuance: the `correct` function can take a `Vector`
of calibration results, in order to average out the predictions.

The relationship between the model scores and the estimated probabilities is now the following:

```julia
#| fig-device-format: "png"
y_hat = sort(predict(model; threshold=false))
f = Figure()
ax = Axis(f[1, 1]; xlabel="Model score", ylabel="P(species)")
lines!(ax, [0, 1], [0, 1]; color = :grey, linestyle = :dash)
lines!(y_hat, correct(C).(y_hat), color=:black)
tightlimits!(ax)
current_figure()
```

The `PlattCalibration` is also an option for calibration, when the relationship
between probabilities and model scores is roughly logistic.
