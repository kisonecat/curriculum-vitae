# Curriculum vitae

My CV, written in a small Haskell DSL and rendered to PDF (via LaTeX and
the `swisscv` class) and to HTML.

```
nix build          # result/cv.pdf, result/cv.html, result/cv-short.pdf, ...
nix run            # the same, into ./_build
nix develop        # a shell with GHC, cabal, HLS, XeLaTeX and the fonts
```

Inside `nix develop`:

```
cabal run cv                    # build every document into _build/
cabal run cv -- cv-short        # just one of them
cabal run cv -- --no-pdf        # HTML and .tex only (fast)
cabal run cv -- --help
cabal test                      # checks for dates, markup and BibTeX
ghcid -c 'cabal repl exe:cv'    # type-check on every save
```

Flakes only see files that git knows about, so `git add` a new file
before `nix build`.

## Where things are

| | |
|---|---|
| `vita/Fowler/*.hs` | **the content**: talks, positions, awards, service, ... one module each |
| `vita/Fowler.hs` | **the documents**: which content goes in which section of the full CV and the short one |
| `papers.bib`, `other-papers.bib` | publications; paste a BibTeX entry in and it appears |
| `src/CV/` | the DSL itself (nothing in it is specific to me) |
| `swisscv/swisscv.cls` | the LaTeX class that styles the PDF |
| `assets/cv.css` | the stylesheet that styles the web page |
| `test/Spec.hs` | tests |
| `notes/` | working notes: things still to add to the CV |

The Ruby system this replaced (`cv.rb`, `cv.rtex`, `index.rhtml`,
`Makefile`) and an earlier Haskell attempt are in the history: see
commit `c66618b`.

## Adding things

A talk, in `vita/Fowler/Talks.hs`:

```haskell
  , talk [rich|Free group actions on $S^n \times S^n$|] (april 20 2021)
      & venue "Topology seminar"
      & place "Ohio State University"
      & url "https://math.osu.edu/"
```

An appointment, an award, a degree:

```haskell
appointment "Associate Professor" "The Ohio State University" (2020 ~> 2026)
  & note "Mathematics 4345: Formal Proof"

entry "[NSF Grant DUE--1915438](http://www.nsf.gov/awardsearch/showAward?AWD_ID=1915438)" (2019 ~> 2025)
  & note [rich|\$320k to build an edtech platform|]

school "Harvard University" "Cambridge, Massachusetts" (1999 ~> 2003)
  [ degree "A.B. in Mathematics" (june 2003) & honors "summa cum laude" ]
```

**Dates** are written as they are said, and formatted for you
(`Jul 13–16, 2020`):

```haskell
2009                              -- a year
june 2009     summer 2010         -- a month, a season
october 31 2026                   -- a day
2003 ~> 2009                      -- a span
july 13 2020 ~> july 16 2020
since (autumn 2023)               -- still going on
```

**Text** is a string literal with a little markup: `*emphasis*`,
`**strong**`, `[shown](url)`, `` `code` ``, `$math$` (TeX), `--` and
`---` for dashes, `~` for a non-breaking space, and `\x` for a literal
`x`. Use `[rich|...|]` instead of `"..."` when the text contains
backslashes, so they need no escaping.

**Publications** come from the `.bib` files. They are parsed and
formatted in Haskell, so the PDF and the web page show the same
citation, with my name in bold and the title linked to the DOI, arXiv
or URL. No bibtex or biber run is involved. A bibliography is a list,
to be filtered like one:

```haskell
publications (publishedSince 2019 papers)
publications (withKeyword "selected" papers)   -- keywords = {selected} in the .bib
publications (withKeys ["MR3159970", "FowlerKennedy1"] papers)
```

## Making another document

A document is a value in `vita/Fowler.hs`; add it to the list in
`vita/Main.hs` and it is built alongside the others.

```haskell
talksOnly :: CV
talksOnly = cv me $ do
  section "Talks" $ do
    stat (length talks) "talks"
    items (newest talks)
```

Useful when cutting a document down: `newest`, `fromYear 2019`,
`current`, `past`, `take n`, and `brief` (drop the description lines).
A section that ends up empty is left out.

## A new kind of entry

Everything shown is an `Entry` (a headline, dates, secondary lines,
notes). To list something new, define a record and say how it becomes
one:

```haskell
data Student = Student { studentName :: Rich, thesis :: Rich, graduated :: Date }

instance Item Student where
  toEntry s = entry (strong (studentName s)) (At (graduated s)) & note (thesis s)
```

See `src/CV/Items.hs` for the ones that exist.

---

http://www.technologyreview.com/news/539131/india-loves-moocs/
