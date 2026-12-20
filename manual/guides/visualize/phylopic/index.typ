#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Phylopic])
#show: usecase

We can interact with the #link("https://www.phylopic.org/")[PhyloPic] API to download (and use) organisms silhouettes in data visualisations.

This is done through the specific `silhouetteplot` function:

```julia
#| fig-device-format: "png"
silhouetteplot(0, 0, PhylopicSilhouette("Ebolavirus"))
```

The size of the silhouette can be changed using the `markersize` keyword:

```julia
#| fig-device-format: "png"
silhouetteplot(0., 0., PhylopicSilhouette("Ebolavirus"), markersize=200)
```

Multiple silhouettes can be plotted as part of the same call, and they can be styled separately. Note that the multiple silhouettes are given as a `Vector`, so there is nothing that prevents you from using different organisms here.

```julia
#| fig-device-format: "png"
x = sort(rand(1:250, 50))
y = sin.(x) .+ randn(length(x)) .* 0.1
s = [PhylopicSilhouette("Ebolavirus") for i in 1:length(x)]
z = collect(LinRange(-1, 1, length(x)))
silhouetteplot(x, y, s, color=z, colorrange=(-1, 1), colormap=:curl, markersize=20)
```

PhyloPic has some silhouettes in greyscale instead of black and white, and these can be handled just fine -- the greyscale area will get the correct color, with decreased intensity.

```julia
#| fig-device-format: "png"
silhouetteplot(0., 0., PhylopicSilhouette("Sicus ferrugineus"), markersize=200, color=colorant"#e8c45d")
```

Finally, we can simply pass a string to `silhouetteplot`, in which case the package will handle grabbing the correct silhouette data using the `Phylopic` package functions.

```julia
#| fig-device-format: "png"
silhouetteplot(0., 0., "Orthobunyavirus oropoucheense", markersize=200, color=:orange)
```
