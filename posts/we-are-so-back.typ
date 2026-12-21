#set document(title: [We are so back])
#metadata((
  title: "We are so back",
  translation_key: "we-are-so-back",
  kind: "post",
  date: "2027-01-10",
  tags: ("announcements", ),
  summary: "An overview of changes to the documentation.",
)) <website-metadata>

#title()

The documentation for ...

based on feedback in class

re-built from the ground up using calepin

now access to documentation as PDF

focus for the documentation

For a long time, the documentation has been part of the validation of new package features, and this turned out to create some counter-productive situations. Waiting for the documentation builds was much longer than checking that the code worked. It was tempting to use the documentation as the _sole_ documentation, rather than a higher-level manual that would add value to the docstrings. And finally, the documentation build process was finnicky, and would sometimes break down for reasons that were always annoying to track down.

The fact is, there is not really a reason to keep track of the documentation for every single package release. Access to the docstrings for your currently installed version are accessible through the Julia REPL, and the purpose of this manual is to show what the package can do _now_

lives in its own repo - explain why

new release cycle where we do features first, then documentation update second

list of methods in usual pages

development of a more complete bestiary of info on models, data, etc
