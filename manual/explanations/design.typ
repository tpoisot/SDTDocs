#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [Design choices])
#show: usecase

Designing a package that deals with varied sources of data, and supports different analyses, is an exercise in decision making. The purpose of this page is to document some of the most important choices. Some of these choices are justified.

= Data representation choices

== Points and polygons are in WGS84 even when layers aren't
This is inherited from the GeoJSON specification:

#quote(block: true, attribution: [#link("https://geojson.org/")[RFC 7946]])[
  The coordinate reference system for all GeoJSON coordinates is a geographic coordinate reference system, using the World Geodetic System 1984 (WGS 84) datum, with longitude and latitude units of decimal degreesThe coordinate reference system for all GeoJSON coordinates is a geographic coordinate reference system, using the World Geodetic System 1984 (WGS 84) datum, with longitude and latitude units of decimal degrees.
]

Internally, the package will handle coordinates properly. When required, use the `reproject` and `interpolate` methods.

== In a model, indices refer to the full pool of variables, not the selected subset
This allows to return to the entire pool of variables.

== Instances are stored as columns
This may be the most confusing choice for many community ecologists, as site by environment matrices are typically represented with sites in rows, and environmental variables in columns.

When doing prediction, especially with applied ML models, the sites are described by their measured variables, which form the feature vector. The vertical nature of this vector is refleted when we assmble the feature matrix: sites are columns.

For example, this matrix $bold(X)$ and its associated label vector $bold(y)$ correctly represents the information for three sites at which the temperature, elevation, and precipitation are known, and where the species is absent, absent, and present.

$ bold(X), bold(y) = mat(
  "temp."_1, "temp."_2, "temp."_3;
  "precip."_1, "precip."_2, "precip."_3;
  "elev."_1, "elev."_2, "elev."_3
), mat(
+; +; -
) $

In practice, this is rarely a concern as the models will check that the data are built correctly, and the information is uaully accessed with the `features`, `instances`, and `labels` methods.

Finally, this is also more efficient in terms of execution, as matrices are column-major in Julia.

= Model choices

== MCC is the default performance measure
By default, everything related to model performance will use the MCC as the refernce measure. This is because the MCC is what works best #cite(<chic20advan>) #cite(<chic21matth>). This is particularly true for binary classification, which is what SDMs are about, where the MCC is a superior alternative to the usual ROC-AUC approach #cite(<chic23matth>).

The functions that look for model improvement will compare whether the models gives a value that is (1) above the no-skill classifier, and (2) better than the previous iteration. It is therefore crucially important that the measure returns a score where the higher values are associated to better models. If not, passing something like `(x) -> 1 - f(x)` as the `optimality` argument is required to avoid selecting the _worst_ model.

== Model thresholds are estimated after final training
TK

It is, nevertheless, possible to circumvent this decision, by calling the `threshold!` method on a trained model, alongside a series of training/validation data.

== Decision trees are defined by their depth and number of nodes
NOT complexity

== Threshold is applied by default
clarify this one - we do binary classification so makes sense, even though real fun is in model scores

== Model is not re-trained when hyper-parameters are changed
need validation + can be changed in combination

= Other design choices

== No type for a boundingbox
explain why - tuples are fine

== No GBIF dataset creation from the package
The web interface from GBIF should remain your favorite option. There is a lot of options that will bring you to the dataset creation, and it never hurts to be reminded of our obligations to data re-use and citation.

== Layers projections are interpolations
This is because points are points, but for layer something happens to the values

== The SDT alias is not exported
the const SDT alias, because of the boundingbox name clash

== Data are cached locally
data are cached locally after the first download

== Layers are not masked when downloaded with a polygon
mask! works in place
