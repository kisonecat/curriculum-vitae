-- | Software projects.
module Fowler.Software (software) where

import CV

software :: [Project]
software =

  -- math25a
  -- section('Research interests')
  -- flavor('I am interested broadly in topology and geometry;
  -- specifically, I study surgery theory, geometric group theory, and
  -- group actions on manifolds.')
  [ project "Ximera Project" "https://github.com/ximeraProject" (since 2012)
      & note [rich|I serve as the technical lead for Ximera, an educational technology platform that reaches hundreds of thousands of learners each year and is now supported by a \$2.125 million grant from the Department of Education.|]

  , project "Doenet" "https://github.com/doenet" (since 2019)
      & note "The NSF-funded Doenet project facilitates the creation of interactive worksheets via a declarative XML-based language for describing math problems."

  , project "manifolds-in-lean" "https://github.com/kisonecat/manifolds-in-lean" (2025)
      & note "Progress toward a classification of 1-manifolds in Lean."

  , project "TikZJax" "https://github.com/kisonecat/tikzjax" (since 2019)
      & note "Using my Pascal compiler targeting WebAssembly, a TikZ environment that runs entirely client-side in the browser."

  , project "autocut" "https://github.com/kisonecat/autocut" (2012 ~> 2021)
      & note "Tools for producing videos quickly: this tool takes a list of video files, listens to the audio to determine where one starts and stops speaking, and builds an edit list suitable to be ingested by other tools."
  ]
