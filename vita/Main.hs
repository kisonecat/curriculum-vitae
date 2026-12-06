module Main (main) where

import CV (cvMain)
import Fowler (short, vita)

-- | Each document here is written to @NAME.pdf@ and @NAME.html@.
main :: IO ()
main =
  cvMain
    [ ("cv", vita)
    , ("cv-short", short)
    ]
