#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [RawData])
#show: usecase.with(
  related: ("RawData",),
)

This transformer is used when the input data do not need to be transformed.

It is very likely the one you would start with, and probably the only transformer you will need. There are some models that require data with a specific transformation. For example, `Logistic` assumes that all training features have mean of 0 and standard deviation of 1. This is handled internally by the classifier when this is required, so it is always safe to use `RawData` even when working with such models.