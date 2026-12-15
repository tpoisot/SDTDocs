#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [STAC catalogues])
#show: usecase

The purpose of this vignette is to demonstrate how we can use the `STAC` package to get data from STAC services. This functionality is supported through an extension, which is only active when the `STAC` package is loaded.

```julia
using STAC
```

The support for STAC is by design very bare-bones, and limited to returning a layer when given an asset (and optionally a polygon). This is because the catalogues themselves can be organized in different ways, and when using STAC data, it behooves the user to understand how the data are organized.

To demonstrate, we will get data from the #link("https://stac.openlandmap.org")[OpenLandMap STAC catalogue]. More public instances of STAC catalogues are available through the #link("https://stacindex.org")[STAC Index]. The OLM catalog contains quite a lot of information, and for this analysis we will grab a layer about human pressure:

```julia
olm = STAC.Catalog("https://s3.eu-central-1.wasabisys.com/stac/openlandmap/catalog.json");
wild_collection = olm["wilderness_li2022.human.footprint"];
wild_item = wild_collection.items["wilderness_li2022.human.footprint_20180101_20181231"];
wild_assets = wild_item.assets["wilderness_li2022.human.footprint_p_1km_s"];
```

This asset can be passed as the first argument to `SDMLayer`, and we if we want to restrict to a specific area, we can additionally give a polygon:

```julia
countries = getpolygon(PolygonData(NaturalEarth, Countries); resolution=10)
aoi = add(
  countries["Ireland"],
  countries["United Kingdom"]
)
L = SDMLayer(wild_assets, aoi)
```

Note that the first argument is a STAC asset, but the usual keywords arguments to crop a layer apply here. The ability to crop is important, because the STAC layers can be very, very large. Information about the resolution and extent of the assets is provided by the STAC catalogue / API.

#calepin.chunk(
  label: "fig-gbif-hexbin",
  fig-device-format: "png",
  fig-caption: [Environmental layer from STAC catalogue with area of interest boundary.],
  fig-alt-text: "Heat map showing environmental layer from STAC data with tempo color gradient and black boundary line",
)[
```julia
f = Figure()
ax = Axis(f[1, 1], aspect=DataAspect())
heatmap!(ax, L; colormap=:tempo)
lines!(ax, aoi, color=:black)
current_figure()
```
]
