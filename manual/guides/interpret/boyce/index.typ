#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Boyce index])
#show: usecase.with(related: ("cbi",),)

We can calculate the Boyce index #cite(<boyc02evalu>) using the `cbi` function.
Specifically, this will report the continuous Boyce index #cite(<hirz06evalu>),
which is a semi-continuous measurement of whether the suitability (model score)
predicts species presence.

= Setting up the model

We will work with two datasets on the distribution of _Turdus migratorius_ in
Switzerland. The _iNaturalist_ dataset will be used for testing, and the _eBird_
dataset for training and validation.

```julia
records = GBIF.download("10.15468/dl.wye52h");
testrecords = GBIF.download("10.15468/dl.m6b3wg");
```

We will use CHELSA2 layers, and setup the appropriate pseudo-absences for this model:

```julia
region = getpolygon(PolygonData(GeoBoundaries, Countries); level=0, country="CHE")
provider = RasterData(CHELSA2, BioClim)
L = Vector{SDMLayer{Float32}}(provider, region)
mask!(L, region)
presencelayer = mask(first(L), records)
background = pseudoabsencemask(DistanceToEvent, presencelayer)
absencelayer = backgroundpoints(nodata(background, d -> (d < 5)|(d>200)), round(Int64, 2sum(presencelayer)))
```

Finally, we will train a model with an additional forward variable selection
step. By this point in the manual, all of this should be familiar.

```julia
model = SDM(PCATransform, Logistic, L, presencelayer, absencelayer)
variables!(model, ForwardSelection)
```

= Continuous Boyce index calculation and output

We can calculate the continuous Boyce index for both the training and testing data:

```julia
trn_cbi = cbi(predict(model, L; threshold=false), presences(model));
tst_cbi = cbi(predict(model, L; threshold=false), testrecords; n=50);
```

The `cbi` method returns a named tuple with the following fields:

```julia
keys(tst_cbi)
```

Let's examine the Boyce index for the training and testing data:

```julia
"""
CBI (testing)  = $(tst_cbi.cbi)
CBI (training) = $(trn_cbi.cbi)
""" |> println
```

The slight drop for the testing data is expected, but the take-home message is
that the model is able to predict species presence from the suitability score
extremely well.

This being said, because all the CBI cares about is that the relationship
between the suitability and the ratio of predicted to expected presences is
increasing (as monotonously as possible), it is important to look at the curve
that plots the center of each suitability bin to the ratio.

```julia
#| fig-device-format: "png"
f = Figure()
ax = Axis(f[1,1], xlabel="Predicted suitability", ylabel="P/E ratio")
hlines!(ax, 1.0, color=:grey60, linestyle=:dash)
lines!(ax, trn_cbi.suitability, trn_cbi.ratio, color=:black, label="Training")
scatter!(ax, tst_cbi.suitability, tst_cbi.ratio, color=:teal, label="Scatter")
xlims!(ax, (0, 1))
ylims!(ax, (0.0, ceil(maximum(trn_cbi.ratio))))
axislegend(position=:lt)
tightlimits!(ax)
current_figure()
```

From this figure, we see that the two datasets share very similar responses to
increase in habitat suitability, and that the ratio gets extremely high at high
habitat suitability. This curve also indicates the point at which the model is
under-estimating presences, which is indicated by ratios lower than unity.

= Bootstrapping

We can generate a distribution of the CBI using bootstrap. For this, it is
sufficient to wrap our model into a `Bagging` model:

```julia
bagged = Bagging(model, 200)
train!(bagged)
```

We can then look at the CBI for all of the component models. Specifically, we
will look at the CBI for all the out-of-sample presence data:

```julia
D = zeros(length(models(bagged)))
for (i,m) in enumerate(models(bagged))
    occ = Occurrences(Occurrences(model)[bagged.bags[i][2]])
    D[i] = cbi(predict(m, L; threshold=false), occ).cbi
end
```

This can be used to generate a null distribution of CBI values for this model,
for example to measure a one-sided $p$-value to test whether the test data is
within the distribution predicted with bootstrap.

```julia
using Statistics
l, m, u = Statistics.quantile(D, [0.025, 0.5, 0.975])
"""
95% C.I. = [$(round(l, digits=3)) -> $(round(u, digits=3))]
Median   =  $(round(m, digits=3))
Test CBI =  $(round(tst_cbi.cbi, digits=3))
p-value  ≈  $(round((sum(tst_cbi.cbi .>= D) + 1)/(length(D) + 1), digits=4))
""" |> println
```
