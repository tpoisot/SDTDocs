#|results: "hidden"
#|echo: false

# This is the code block that starts every single vignette - this ensures that
# results are reproducible across runs on the website
import Random; Random.seed!(1312)
using SpeciesDistributionToolkit
const SDT = SpeciesDistributionToolkit
using CairoMakie

# We set the theme for CairoMakie here
sdt_theme = Theme(;
    backgroundcolor = :transparent,
    fontsize = 14,
    # Figures have a transparent background - this is important as we want to ensure
    # that they work well when we switch to dark mode in the website, which simply
    # adds a color inversion filter
    Figure = (;
        backgroundcolor = :transparent,
    ),
    # The axis has been customized a little bit more, mostly to make the label size
    # a little more prominent. Some of the default alignment have also been changed
    # to make the plots nicer.
    PolarAxis = (;
        backgroundcolor = :transparent,
        clip = false,
        titlealign = :left,
        titlesize = 15,
        titlegap = 9,
    ),
    Axis = (;
        backgroundcolor = :transparent,
        xlabelpadding = 13,
        ylabelpadding = 13,
        xlabelsize = 15,
        ylabelsize = 15,
        xticklabelsize = 13,
        yticklabelsize = 13,
        xgridstyle = :solid,
        ygridstyle = :solid,
        titlealign = :left,
        titlesize = 15,
        titlegap = 9,
    ),
    # We export the figures at a slightly larger resolution, as this will make them
    # look nicer on high-res screens. Because we generate a LOT of figures in the
    # documentation, we don't go overboard with the resolution.
    CairoMakie = (; px_per_unit = 2),
);
set_theme!(sdt_theme);
