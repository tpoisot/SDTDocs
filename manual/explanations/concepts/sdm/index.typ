#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [What are SDMs?])
#show: usecase

In this page, we will list a few important elements that stand at the interface
between SDMs as a quantitative object, SDMs as a tool for ecological
interpretation, and SDMs as the reification of some of our notions about niches.
It is important to realize that SDMs are _all of this_.

#calepin.elements.callout(kind: "caution", title: [A note about this section])[
  This section is _not_ an introduction to the theory and practice of SDMs. It
  is intended to provide a high-level discussion of some crucially important
  concepts in the design of SDMs, and additionally to provide commentary on how
  these concepts have been accounted for when designing the package.
]

SDMs are _applied_ machine learning. This is not a new or particularly original
idea, as other researchers have written about this at length before
#cite(<beer21speci>). But it is important to state this, as a lot (read:
virtually all) design decisions in the package have been made with a ML mindset.
To summarize it: the purpose of SDM as ML is prediction, and the compromises
that make us less effective at inference are acceptable. The two cultures in
statistical modeling #cite(<brei01stati>) may not be that different from one
another, but the work we want to support aims at prediction. This is not to say
that SDMs are _purely_ a statistical method. There is a lot of room for the use
of ecological knowledge in their development, and more importantly, in their
interpretation.

- SDMs as tools for interpretation

SDMs are a manifestion of some of our strongly held beliefs about the ecological
niche of species #cite(<sobe07grinn>). It goes a little bit like this: organisms
have some range of conditions where they can live; these conditions are
non-randomly distributed in space; by observing organisms in space, we are
indirectly sampling their position in the space of variables, and therefore
their spatial distribution is a reflection of their niche #cite(<pull00relat>).
This is technically correct, but it ignores a series of important considerations
which all limit the interpretation of SDMs results (more on this later in this
page). First, although it is true that the spatial mapping of the niche limits
the distribution, we almost never understand (or have data on) the niche forming
axes: all information extracted by the models rely on correlations. Second, the
spatial distribution of organisms are limited by processes that are entirely
unrelated to the niche, notably dispersal ability, historical legacies, and
biotic interactions #cite(<dam18disen>): as these are extremely difficult to
measure, and more difficult yet to include in models #cite(<boul12accou>), the
reconstruction of the niche from distribution data is, if possible, outside the
purview of SDMs.

= What are SDMs?

It is surprisingly difficult to give an operational definition of SDMs which
will not alienate at least one of your readers. For the purpose of reading this
manual, we would like to introduce the following definition: an SDMs is a
trained model which, based on the distribution of species observations in the
space defined by relevant environmental covariates, is able to predict a score
that increases when the observation of this species becomes increasingly likely.

SDMs are usually represented spatially, and this makes sense as the distribution
of a species is an essentially spatial concept. But the SDMs are able to make
spatial prediction _only_ because we have information about the spatial
distribution of the values of the models' covariates. As such, SDMs do not
really predict in geographical space: they predict over vectors of variables,
which can then be projected in space. But this spatial information is, most of
the time, what we actually care about; as we discussed in the introduction of
this page, the position of a predicted presence/absence in the space of the
environmental predictors is not fundamentally about the species' niche, and so
we need to take these results with a grain of salt.

This gives rise to a more operation definition: an SDMs is a trained model
which, when it is robust and able to generalize, can be used to map out the
distribution of a species in geographical space, based on correlations between
this species presence at locations that differ in their environmental
conditions.

These definitions only differ insofar as we adopt the perspective of predicition
(SDMs make predictions in the space of the environment) or the perspective of
biogeography (SDMs make predictions that we can put on a map).

= Why do we use SDMs?

= Species distribution and the niche

- fundamental v. realized
- definition of the niche ought to be clear and based on individuals/populations
- exploration of niche space is likely to be limited by dispersal
- species interactions limit niche or artificially expand it
- can look at overlap in environmental space but no guarantee that this is meaningful

= A few things that SDM can say

= A lot more things that SDM cannot say
