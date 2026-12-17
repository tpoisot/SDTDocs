#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Clustering])
#show: usecase

The purpose of this vignette is to demonstrate how we can use the `Clustering` package to apply k-means, DBSCAN, or fuzzy C-means on layers.

This functionality is supported through an extension, which is only active when the `Clustering` package is loaded.


```julia
using Clustering
```

The support is currently limited to clustering methods that take a matrix of features, as distance matrices for large layers risk getting extremely large. To illustrate how the integration with `Clustering` works, we will get data from CHELSA2:

```julia
region = getpolygon(PolygonData(NaturalEarth, Countries); resolution = 10)["Panama"]
L = Vector{SDMLayer{Float32}}(RasterData(CHELSA2, BioClim), region; layers = [1,3,8,12],)
mask!(L, region)
```

```julia
#| echo: false
reconcile!(L) # This is needed as one of the layers is slightly off for... reasons?
```

It makes more sense to normalize these layers, so they all have unit variance and a mean of zero:

```julia
import Statistics
L = (L .- Statistics.mean.(L)) ./ Statistics.std.(L)
```

The syntax is the exact same as the `Clustering` package, with the feature matrix replaced by the vector of layers. For example, k-means with k=3 on these input data is done with:

```julia
K = kmeans(L, 3)
```

Note that this will return a `Clustering` result object, which can therefore be validated using any measure of clustering performance. Under the hood, the package is converting the stack of layers into a matrix, which is what `Clustering` handles.

To bring this result back to a layer, we can use the following syntax:

```julia
k = SDMLayer(K, L)
```

The last argument must be a layer (or a vector of layers), which will be used as a template to store the output values in. In the case of `kmeans`, this is the cluster to which each pixel is assigned. We must pass a layer here because the clustering result has no information that would allow us to re-create the layer from scratch. For example, it has no CRS, no coordinates, etc.

The layer given as the second argument here is NOT modified, and the object returned in `k` is a new layer.

We can get the quality of this clustering with:

```julia
clustering_quality(L, K; quality_index = :davies_bouldin)
```

We can take a look at this clustering:

```julia
#| label: "fig-clustering-kmeans"
#| fig-device-format: "png"
#| fig-caption: "Output of the clustering with k-means, k=3."
f = Figure()
c = Makie.categorical_colors(:tab10, maximum(k))
ax = Axis(f[1,1], aspect=DataAspect())
heatmap!(ax, k, colormap=c)
lines!(ax, region, color=:black)
hidespines!(ax)
hidedecorations!(ax)
f
```

Fuzzy C-means is also supported. We can get three fuzzy clusters (under a fuzzyness parameter of 2) with:

```julia
F = fuzzy_cmeans(L, 3, 2)
f = SDMLayer(F, L)
```

Each layer represents the membership of a pixel to each of the fuzzy clusters. If required, these can be passed through `mosaic` with `argmax` to get the most likely cluster, or we can look at the membership of each pixel to the first fuzzy cluster:

```julia
#| label: "fig-clustering-cmeans"
#| fig-device-format: "png"
#| fig-caption: "Membership of each pixel to the first of three fuzzy clusters, with a fuzzyness parameter of 2."
fig = Figure()
ax = Axis(fig[1,1], aspect=DataAspect())
hm = heatmap!(ax, f[1], colormap=Reverse(:navia), colorrange=(0, 1))
lines!(ax, region, color=:black)
hidespines!(ax)
hidedecorations!(ax)
Colorbar(fig[1,2], hm)
fig
```