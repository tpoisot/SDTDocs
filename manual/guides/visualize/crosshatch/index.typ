#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Cross-hatching])
#show: usecase

SDT offers some ability to cross-hatch polygons, and to turn layers into polygons for cross-hatching.

```julia
regions = getpolygon(PolygonData(OneEarth, Bioregions))["Region" => "Central America"]
landmass = getpolygon(PolygonData(NaturalEarth, Land))
regions = intersect(regions, landmass)
```

= Cross-hatching

The `crosshatch` function returns a polygon that has cross-hatches, the spacing and angle of which can be modified.

```julia
#| fig-device-format: "png"
poly(regions; color = :grey90, label = "Central America region")
poly!(
    regions["Name" => "Central American Mixed Forests"];
    color = :forestgreen,
    alpha = 0.2,
    label = "Central American Mixed Forests",
)
lines!(
    crosshatch(
        regions["Name" => "Central American Mixed Forests"];
        spacing = 0.8,
        angle = 45.0,
    );
    label = "Central American Mixed Forests",
    color = :forestgreen,
)
lines!(
    regions;
    color = :grey10,
    label = "Central America region",
)
axislegend(; unique = true, merge = true, position = :lb)
hidedecorations!(current_axis())
hidespines!(current_axis())
current_figure()
```

In cases where we want to deal with multiple sub-regions within the same polygon, it is a good idea to start by cross-hatching the entire region, and the intersecting this with an area of interest.

```julia
hatch = crosshatch(regions; angle = 35)
```

For example, we will illustrate this by having the regions of mixed and other forests hatched. Because the hatching is defined for the entire region, the lines flow across the region boundaries, which would not be the case if we had used the `crosshatch` function on all regions invidually.

```julia
#| fig-device-format: "png"
poly(regions; color = :grey90, label = "Central America region")
for region in regions
    region_name = region.properties["Name"]
    if contains(region_name, "Forests")
        if contains(region_name, "Mixed")
            lines!(intersect(region, hatch); color = :forestgreen, label = "Mixed forests")
        else
            lines!(intersect(region, hatch); color = :orange, label = "Other forests")
        end
    end
end
lines!(regions; color = :grey10)
axislegend(; unique = true, merge = true, position = :lb, framevisible = false)
hidedecorations!(current_axis())
hidespines!(current_axis())
current_figure()
```

= Polygons from layers

There is a function to generate a polygon (or a multi-polygon) from a boolean layer. We will use it to highlight which area are in the top and bottom 15% of total annual precipitation:

```julia
camf = regions["Name" => "Central American Mixed Forests"]
precipitation = SDMLayer(
    RasterData(CHELSA2, Precipitation),
    camf
)
mask!(precipitation, camf)
```

We will create mask that corresponds to the top and bottom 15% of precipitation values:

```julia
import Statistics
dry = precipitation .<= Statistics.quantile(precipitation, 0.15)
wet = precipitation .>= Statistics.quantile(precipitation, 0.85)
```

This can be turned into a polygon with:

```julia
dry_poly = polygonize(dry)
wet_poly = polygonize(wet)
```

And we can finally plot. Note that the crosshatching is returned as a striped polygon, so we draw more attention to the hatched values by using `poly` instead of `lines`.

```julia
#| fig-device-format: "png"
f = Figure()
ax = Axis(f[1, 1]; aspect = DataAspect())
poly!(ax, camf; color = :grey94, label = "Central American Mixed Forests")
poly!(ax, dry_poly; color = :orange, label = "Low precipitation", alpha = 0.2)
poly!(ax, wet_poly; color = :skyblue, label = "High precipitation", alpha = 0.2)
poly!(ax, crosshatch(dry_poly; spacing = 0.3, angle = 40); color = :orange, alpha = 0.7)
poly!(ax, crosshatch(wet_poly; spacing = 0.3, angle = 40); color = :skyblue, alpha = 0.7)
lines!(ax, dry_poly; color = :orange, label = "Low precipitation")
lines!(ax, wet_poly; color = :skyblue, label = "High precipitation")
lines!(ax, camf; color = :black, linewidth = 2)
axislegend(; unique = true, merge = true, position = :lb, framevisible = false)
hidedecorations!(ax)
hidespines!(ax)
current_figure()
```