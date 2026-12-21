#! /usr/bin/bash
find manual/ -type f -name "index.typ" -not -path "*/.calepin/*" -printf '%h\n' | xargs -I {} calepin compile {}/index.typ _public/{}/source.{ext} --format script --root . --config .github/workflows/config.toml
