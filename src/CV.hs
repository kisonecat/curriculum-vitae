-- | A small language for writing a curriculum vitae.
--
-- Import this one module (with @OverloadedStrings@) to write a CV:
--
-- > import CV
-- >
-- > me :: Person
-- > me = (person "Ada" "Lovelace") { position = "Analyst" }
-- >
-- > vita :: CV
-- > vita = cv me $ do
-- >   section "Talks" $ items
-- >     [ talk "Notes on the Analytical Engine" (october 1843)
-- >         & venue "Scientific Memoirs"
-- >     ]
-- >
-- > main :: IO ()
-- > main = cvMain [("cv", vita)]
--
-- The pieces:
--
-- ["CV.Rich"]      prose with emphasis, links and mathematics
-- ["CV.Date"]      dates and periods, written as one says them
-- ["CV.Items"]     talks, appointments, degrees, and so on, as data
-- ["CV.Bib"]       BibTeX files as lists of publications
-- ["CV.Document"]  arranging all of that into sections
-- ["CV.Main"]      writing the HTML and the PDF
module CV
  ( module CV.Rich
  , module CV.Date
  , module CV.Items
  , module CV.Document
  , module CV.Main
    -- * Bibliographies
  , Bibliography
  , BibEntry
  , embedBibliography
  , readBibliography
  , newestFirst
  , ofType
  , withKeyword
  , withKeys
  , publishedSince
  , authoredBy
  ) where

import CV.Bib
import CV.Date
import CV.Document
import CV.Items
import CV.Main
import CV.Rich
