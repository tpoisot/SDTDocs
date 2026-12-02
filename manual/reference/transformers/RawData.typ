#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [RawData])
#show: usecase.with(
  related: ("RawData",),
)

This transformer is used when the input data do not need to be transformed. It is very likely the one you would start with.