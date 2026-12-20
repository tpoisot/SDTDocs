#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [What are SDMs?])
#show: usecase

In this page, we will list a few important elements that stand at the interface between SDMs as a quantitative object, SDMs as a tool for ecological interpretation, and SDMs as the reification of some of our notions about niches. It is important to realize that SDMs are _all of this_.

- SDMs as ML
- SDMs as tools for interpretation
- SDMs as maybe about the niche

= What are SDMs?

It is surprisingly difficult to give a definition of SDMs which will not alienate at least one of your readers. For the purpose of reading this manual, we would like to introduce the following definition: an SDMs is a trained model which, based on the distribution of species observations in the space defined by relevant environmental covariates, is able to predict a score that increases when the observation of this species becomes increasingly likely.

SDMs are usually represented spatially, and this makes sense as the distribution of a species is an essentially spatial concept. But the SDMs are able to make spatial prediction _only_ because we have information about the spatial distribution of the values of the models' covariates. As such, SDMs do not really predict in geographical space: they predict over vectors of variables, which can then be projected in space.

= Why do we use SDMs?

= Species distribution and the niche

- fundamental v. realized
- definition of the niche ought to be clear and based on individuals/populations
- exploration of niche space is likely to be limited by dispersal
- species interactions limit niche or artificially expand it
- can look at overlap in environmental space but no guarantee that this is meaningful

= A few things that SDM can say

= A lot more things that SDM cannot say
