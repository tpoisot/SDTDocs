#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [Design choices])
#show: usecase

Designing a package that deals with varied sources of data, and supports different analyses, is an exercise in decision making. The purpose of this page is to document some of the most important choices. Some of these choices are justified.

= Data representation choices

== Points and polygons are in WGS84 even when layers aren't

This is inherited from the GeoJSON specification. Internally, the package will handle coordinates properly.

== In a model, indices refer to the full pool of variables, not the selected subset

This allows to return to the entire pool of variables.

== Instances are stored as columns

Instances are vectors, and so the feature matrix reflects this.

= Model training choices

== MCC is the default performance measure

By default, everything related to model performance will use the MCC as the refernce measure. This is because the MCC is what works best #cite(<chic20advan>) #cite(<chic21matth>). This is particularly true for binary classification, which is what SDMs are about, where the MCC is a superior alternative to the usual ROC-AUC approach #cite(<chic23matth>).


== Model thresholds are estimated after final training

TK

It is, nevertheless, possible to circumvent this decision, by calling the `threshold!` method on a trained model, alongside a series of training/validation data.


= Other design choices

3. data are cached locally after the first download
7. mask! works in place
2. the const SDT alias, because of the boundingbox name clash