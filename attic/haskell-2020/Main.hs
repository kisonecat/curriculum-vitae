{-# LANGUAGE OverloadedStrings #-}

module Main where

import CurriculumVitae
import Data.Time.Calendar

uchicago = education "University of Chicago" `during` (Year 2003 +=+ Year 2009)
                       -- { city = "Chicago, Illinois"
                       -- , degrees = [ degree "M.S. in Mathematics" `at` (June 2005)
                       --             , degree "Ph.D. in Mathematics" `at` (June 2009)
                       --             ]
                       -- } 

harvard = education "Harvard University" `during` (Year 1999 +=+ Year 2003)
                      -- { city = "Cambridge, Massachusetts"
                      -- , degrees = [ degree "A.B. in Mathematics" `withHonor` "summa cum laude" `at` (June 2003)
                      --             , degree "Junior Phi Beta Kappa"
                      --             ]
                      -- } 

fowler = Vita { educations = [ uchicago, harvard ]
              , presentations = [
                  aPresentation { title = "Some iterative geometry"
                                , conference = Just "Undergraduate Mathematics Club"
                                , website = Just $ URL "https://events.uconn.edu/event/79150/2020-10-07"
                                , location = Just "University of Connecticut"
                                } `at` (October 2020)
                  ]
              }

main :: IO ()
main = do
  putStrLn (show fowler)


