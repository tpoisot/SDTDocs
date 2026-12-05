using SpeciesDistributionToolkit
const SDT = SpeciesDistributionToolkit

using CairoMakie

using PrettyTables

import Dates

import Random
Random.seed!(1312)

lakes = getpolygon(PolygonData(NaturalEarth, Lakes))
land = getpolygon(PolygonData(NaturalEarth, Land))
mx = getpolygon(PolygonData(NaturalEarth, Countries))["Mexico"]

GBIF.doi("10.15468/dl.tpnqhh")
records = Occurrences(mask(GBIF.download(GBIF.doi("10.15468/dl.tpnqhh")["key"]), mx))
records = Occurrences(thin(records, 20.))

extent = SDT.boundingbox(mx, padding=2.0)
boundaries = clip(land, extent) - clip(lakes, extent)

rasterdata = RasterData(WorldClim2, BioClim)

climate = Vector{SDMLayer{Float32}}(rasterdata, mx)
mask!(climate, mx)

presencelayer = mask(first(climate), records)
absencemask = pseudoabsencemask(DistanceToEvent, presencelayer)
absencelayer = backgroundpoints(nodata(absencemask, x -> (x <= 25)|(x >= 400)).^0.8, 2sum(presencelayer))

model = SDM(RawData, Logistic, climate, presencelayer, absencelayer)

f = Figure()
ax = Axis(f[1,1])
poly!(ax, boundaries, color=:grey90)
scatter!(ax, model, color=labels(model), colormap=[:grey40, :forestgreen], markersize=5)
lines!(ax, mx, linestyle=:dash, color=:black)
lines!(ax, boundaries, color=:grey20)
tightlimits!(ax)
current_figure()

Cv0,Ct0 = crossvalidate(model)

variables!(model, ForwardSelection)

featurenames = [
    layerdescriptions(rasterdata)[v]
    for v in layers(rasterdata)[variables(model)]
]

Cv0,Ct0 = crossvalidate(model)

feature_imp = [
    featureimportance(PartialDependence, model, v; threshold=false)
    for v in variables(model)
]
mimp = last(findmax(feature_imp))

f = Figure()
ax = Axis(f[1,1], xlabel=featurenames[mimp], ylabel = "Partial dependence")
lines!(ax, explainmodel(PartialDependence, model, variables(model)[mimp]; threshold=false)..., color=:black)
ylims!(ax, (0, 1))
tightlimits!(ax)
current_figure()

f = Figure()
ax = Axis(f[1,1])
poly!(ax, boundaries, color=:grey90)
hm = heatmap!(ax, predict(model, climate; threshold=false), colormap=:tempo, colorrange=(0, 1))
lines!(ax, mx, linestyle=:dash, color=:black)
lines!(ax, boundaries, color=:grey20)
Colorbar(f[1,2], hm)
current_figure()

proj = Projection(SSP245, EC_Earth3_Veg)
future = Vector{SDMLayer{Float32}}(rasterdata, proj, mx; timespan = Dates.Year(2061) => Dates.Year(2080))
mask!(future, mx)

f = Figure()
ax = Axis(f[1,1])
poly!(ax, boundaries, color=:grey90)
hm = heatmap!(ax, predict(model, future; threshold=false), colormap=:tempo, colorrange=(0, 1))
lines!(ax, mx, linestyle=:dash, color=:black)
lines!(ax, boundaries, color=:grey20)
Colorbar(f[1,2], hm)
current_figure()

gl = gainloss(
    predict(model, future),
    predict(model, climate)
)

f = Figure()
ax = Axis(f[1,1])
poly!(ax, boundaries, color=:grey90)
heatmap!(ax, gl, colorrange=(-1, 1), colormap=[:orange, :black, :teal])
lines!(ax, mx, linestyle=:dash, color=:black)
lines!(ax, boundaries, color=:grey20)
current_figure()
