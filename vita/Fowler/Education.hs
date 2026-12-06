-- | Education.
module Fowler.Education (education) where

import CV

education :: [School]
education =
  [ school "University of Chicago" "Chicago, Illinois" (2003 ~> 2009)
      [ degree "Ph.D. in Mathematics" (june 2009)
      , degree "M.S. in Mathematics" (june 2005)
      ]

  , school "Harvard University" "Cambridge, Massachusetts" (1999 ~> 2003)
      [ degree "A.B. in Mathematics" (june 2003) & honors "summa cum laude"
      ]
      & note "Junior Phi Beta Kappa."
  ]
