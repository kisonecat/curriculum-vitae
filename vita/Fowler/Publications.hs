{-# LANGUAGE TemplateHaskell #-}

-- | Publications, straight from the BibTeX files in the repository
-- root.  To add a paper, paste its BibTeX entry into the file.
module Fowler.Publications (papers, otherPapers) where

import CV

-- | Refereed papers: @papers.bib@.
papers :: Bibliography
papers = newestFirst $(embedBibliography "papers.bib")

-- | Everything else (expository pieces, the thesis, preprints):
-- @other-papers.bib@.
otherPapers :: Bibliography
otherPapers = newestFirst $(embedBibliography "other-papers.bib")
