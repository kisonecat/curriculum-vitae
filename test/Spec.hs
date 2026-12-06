{-# LANGUAGE QuasiQuotes #-}

-- | Checks for the parts of the DSL with rules worth pinning down:
-- how periods are abbreviated, what the markup means, and how BibTeX
-- is read and cited.  Run with @cabal test@ (or @nix flake check@).
module Main (main) where

import CV
import CV.Bib (authors, family, given, parseBibliography, title, year)
import CV.Bib.Format (formatReference)
import CV.Bib.TeX (detexPlain)
import CV.Render.LaTeX (richTeX)
import Control.Monad (unless)
import Data.IORef
import Data.Text (Text)
import Data.Text qualified as T
import System.Exit (exitFailure)

main :: IO ()
main = do
  failures <- newIORef (0 :: Int)
  let check :: (Eq a, Show a) => String -> a -> a -> IO ()
      check name actual expected =
        unless (actual == expected) $ do
          modifyIORef failures (+ 1)
          putStrLn ("FAIL " ++ name ++ "\n  expected: " ++ show expected ++ "\n  actual:   " ++ show actual)

      period name p expected = check ("period: " ++ name) (formatPeriod Compact p) expected

  -- Dates ------------------------------------------------------------
  period "year" 2013 "2013"
  period "month" (may 2019) "May 2019"
  period "season" (fall 2006) "Fall 2006"
  period "day" (october 31 2026) "Oct 31, 2026"
  period "years" (2003 ~> 2009) "2003–2009"
  period "ongoing" (since 2020) "2020–"
  period "ongoing season" (since (summer 2019)) "Summer 2019–"
  period "days in a month" (july 13 2020 ~> july 16 2020) "Jul 13–16, 2020"
  period "days across months" (may 30 2011 ~> june 3 2011) "May 30–Jun 3, 2011"
  period "months across years" (june 2018 ~> july 2019) "Jun 2018–Jul 2019"
  period "months in a year" (march 2019 ~> may 2019) "Mar–May 2019"
  period "season to year" (summer 2010 ~> 2018) "Summer 2010–2018"
  period "year to season" (2014 ~> spring 2015) "2014–Spring 2015"
  check "long day" (formatDate Long (june 5 2009)) "June 5, 2009"
  check "long ongoing" (formatPeriod Long (since 2020)) "2020–present"
  check "dates sort" (maximum [june 2009, 2009, june 5 2009, summer 2009 :: Date]) (june 5 2009)
  check "newest" (map entryTitle (newest [entry "a" 2001, entry "b" (may 2003), entry "c" 2002])) ["b", "c", "a"]
  check "current" (map entryTitle (current [entry "a" (since 2001), entry "b" 2003])) ["a"]
  check "fromYear" (map entryTitle (fromYear 2010 [entry "a" (2001 ~> 2012), entry "b" 2003, entry "c" (since 2000)])) ["a", "c"]

  -- Markup -----------------------------------------------------------
  check "plain text" ("hello" :: Rich) (text "hello")
  check "emphasis" ("*summa cum laude*" :: Rich) (emph (text "summa cum laude"))
  check "strong" ("**PI**, NSF" :: Rich) (strong (text "PI") <> text ", NSF")
  check "dashes" ("2003--2009 --- yes" :: Rich) (text "2003–2009 — yes")
  check "apostrophe" ("Wall's" :: Rich) (text "Wall’s")
  check "link" ("[home](https://example.com/~me)" :: Rich) (link "https://example.com/~me" (text "home"))
  check "math" ("on $S^n$" :: Rich) (text "on " <> math "S^n")
  check "math verbatim" [rich|$\mathbb{Z}/p \times \mathbb{Z}/p$|] (math "\\mathbb{Z}/p \\times \\mathbb{Z}/p")
  check "escaped dollar" [rich|\$320k|] (text "$320k")
  check "stray star is text" ("2 * 3" :: Rich) (text "2 * 3")
  check "unclosed is text" ("*oops" :: Rich) (text "*oops")
  check "latex escaping" (richTeX "R&D at 100% [x](http://a.b/c_d#e)") "R\\&D at 100\\% \\href{http://a.b/c\\_d\\#e}{x}"
  check "latex math untouched" (richTeX "$\\alpha_1$-approximation") "$\\alpha_1$-approximation"

  -- BibTeX -----------------------------------------------------------
  let bib =
        parseBibliography "test.bib" $
          T.unlines
            [ "Some stray text."
            , "@String{j-AGT = \"Algebr. Geom. Topol.\"}"
            , "@article {MR3159970,"
            , "    AUTHOR = {Davis, Michael W. and Fowler, Jim and Lafont,"
            , "              Jean-Fran{\\c{c}}ois},"
            , "     TITLE = {Aspherical manifolds that cannot be triangulated},"
            , "   JOURNAL = j-AGT,"
            , "    VOLUME = {14}, YEAR = 2014, NUMBER = {2},"
            , "     PAGES = {795--803},"
            , "       DOI = {10.2140/agt.2014.14.795},"
            , "}"
            , "@incollection(hulls,"
            , "  author = \"J. Johnson Jr. and Ludwig van Beethoven and\","
            , "  title = \"Convex hulls of {C}oxeter groups {$\\Bbb Z_{/p}$}\","
            , "  booktitle = {Function spaces}, pages = \"1-9\", publisher = {de Gruyter}, address = {Berlin}, year = {2002})"
            ]
      (davis, hulls) = case bib of
        [d, h] -> (d, h)
        _ -> error "expected two entries"
      me n = family n == "Fowler"

  check "entries" (length bib) 2
  check "year" (year davis) (Just 2014)
  check "names" [(given n, family n) | n <- authors davis] [("Michael W.", "Davis"), ("Jim", "Fowler"), ("Jean-François", "Lafont")]
  check "name forms" (map family (authors hulls)) ["Johnson", "van Beethoven"]
  check "title math" (title hulls) (text "Convex hulls of Coxeter groups " <> math "\\mathbb Z_{/p}")
  check "accents" (map detexPlain ["Poincar\\'e", "Erd\\H{o}s", "Rossi\\u\\i skaya", "G{\\\"o}del", "{\\TeX} and \\LaTeX{} too"])
    (["Poincaré", "Erdős", "Rossiĭskaya", "Gödel", "TeX and LaTeX too"] :: [Text])
  check "article"
    (formatReference me davis)
    ( text "Davis, M.\160W., " <> strong (text "Fowler, J.") <> text ", Lafont, J.-F. "
        <> link "https://doi.org/10.2140/agt.2014.14.795" (text "Aspherical manifolds that cannot be triangulated")
        <> text ". " <> emph (text "Algebr. Geom. Topol.") <> text " 14(2), 795–803."
    )
  check "chapter"
    (plain (formatReference me hulls))
    "Johnson Jr., J., van Beethoven, L. Convex hulls of Coxeter groups \\mathbb Z_{/p}. In Function spaces, 1–9. de Gruyter, Berlin."
  check "selection" (map year (publishedSince 2010 bib)) [Just 2014]

  n <- readIORef failures
  if n == 0
    then putStrLn "All checks passed."
    else putStrLn (show n ++ " check(s) failed.") >> exitFailure
