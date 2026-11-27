#| echo: false
#| results: "hidden"
#| eval: true

using CommonMark
using SpeciesDistributionToolkit
import Base.Docs

parser = Parser()
enable!(parser, [TableRule(), MathRule(), FootnoteRule()])

function docstring(elem)
    ds = Base.Docs.doc(elem)
    ast = parser(string(ds))
    typst_output = typst(ast)
    cleaned_output = replace(typst_output, "```julia" => "```")
    println(cleaned_output)
end