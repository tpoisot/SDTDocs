#|results: "hidden"
#|echo: false

import Random;
Random.seed!(1312)
using SpeciesDistributionToolkit
const SDT = SpeciesDistributionToolkit
using CairoMakie

# This now sets the theme for CairoMakie
update_theme!(;
    backgroundcolor=:white,
    fontsize=13,
    Figure=(;
        backgroundcolor=:transparent
    ),
    PolarAxis=(;
        backgroundcolor=:white
    ),
    Axis=(;
        backgroundcolor=:white,
        xlabelpadding=8,
        ylabelpadding=8,
        xlabelsize=14,
        ylabelsize=14,
        xticklabelsize=13,
        yticklabelsize=13,
        xgridstyle=:dot,
        ygridstyle=:dot,
        titlealign=:left,
        titlesize=15,
        titlegap=9,
    ),
    CairoMakie=(; px_per_unit=3),
);