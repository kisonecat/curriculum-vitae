-- | Jim Fowler's curriculum vitae.
--
-- The material lives in the @Fowler.*@ modules, one per kind of
-- thing.  This module decides what goes where: each value below is a
-- complete document, and "Main" turns each into a PDF and a web page.
module Fowler
  ( me
  , vita
  , short
  ) where

import CV
import Fowler.Awards
import Fowler.Conferences
import Fowler.Education
import Fowler.Positions
import Fowler.Publications
import Fowler.Service
import Fowler.Software
import Fowler.Talks

me :: Person
me =
  (person "Jim" "Fowler")
    { position = "Professor of Mathematics"
    , affiliation = "The Ohio State University"
    , contact =
        [ "231 West 18th Avenue"
        , "Columbus, Ohio 43210"
        , "(773) 809--5659"
        , "[fowler@math.osu.edu](mailto:fowler@math.osu.edu)"
        , "[math.osu.edu/\\~fowler](http://www.math.osu.edu/~fowler/)"
        ]
    }

-- | The complete CV: everything, newest first.
vita :: CV
vita = cv me $ do
  section "Education" $
    items education

  section "Employment and teaching" $
    items positions

  section "Awards, fellowships, grants" $
    items awards

  section "Software" $
    items software

  section "Publications" $ do
    publications papers

  section "Other papers" $
    publications otherPapers

  section "Talks and presentations" $ do
    stat (length talks) "talks"
    items (newest talks)

  section "Other conferences attended" $
    items (newest attended)

  section "Professional activities and service" $
    items service

-- | A short version: appointments without the course lists, and
-- only what is recent or still going on.
short :: CV
short = cv me $ do
  section "Education" $
    items (map brief education)

  section "Appointments" $
    items (map brief (fromYear 2009 positions))

  section "Grants and awards" $
    items (fromYear recently awards)

  section "Recent publications" $ do
    publications (publishedSince recently papers)
    remark "Complete list in the full CV."

  section "Software" $
    items (current software)

  section "Recent talks" $ do
    caption (shown (length talks) <+> "since 2000")
    items (take 8 (newest talks))

  section "Current service" $
    items (map brief (current service))
  where
    recently = 2019
