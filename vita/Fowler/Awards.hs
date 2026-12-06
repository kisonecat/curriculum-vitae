-- | Awards, fellowships and grants.
module Fowler.Awards (awards) where

import CV

awards :: [Entry]
awards =
  [ entry "[Department of Education Grant P116T230012](https://www2.ed.gov/programs/otp/awards.html)" (2023 ~> 2026)
      & note [rich|**\$2.125 million**; scaling Ximera for enduring impact|]

  , entry "[NSF Grant DUE--1915438](http://www.nsf.gov/awardsearch/showAward?AWD_ID=1915438)" (2019 ~> 2025)
      & note [rich|\$320k to build an edtech platform (Doenet) empowering faculty to run online learning experiments|]

  , entry "[NSF Grant DUE--1916606](http://www.nsf.gov/awardsearch/showAward?AWD_ID=1916606)" (2019 ~> 2023)
      & note [rich|Recommended for funding; \$140k for the Young Mathematicians Conference|]

  , entry "[Millions of views on YouTube](https://www.youtube.com/user/kisonecat/about)" (may 2019)
      & note "My calculus videos have been viewed more than 6.5 million times."

  , entry "[Building a Buckeye calculus community (SEMINAL)](http://www.aplu.org/projects-and-initiatives/stem-education/seminal/about-seminal/)" (february 2018)
      & note [rich|\$90k to sustain success in implementing active learning in undergraduate mathematics classes|]

  -- --Aug 2020')
  , entry "[Ohio Open Ed Collaborative, Team Lead, Calculus 1 and 2](https://affordablelearning.ohiolink.edu/grantgroupcohort2/calculus1)" (june 2018 ~> july 2019)
      & note "Support to make Ximera resources useful to instructors at other schools"

  , entry "[NSF Grant DUE--1505246](http://www.nsf.gov/awardsearch/showAward?AWD_ID=1505246)" (2015 ~> 2018)
      & note [rich|\$248k for creating and curating linear algebra materials.|]

  -- \item \$8k matching funds for an Ohio State ``Affordable Learning Open Impact Grant.''  \textit{Awarded December 2015.}
  -- \item \$95k from the Office of Distance Education and eLearning along with Enrollment Services \& Undergraduate Education for the open calculus project.  \textt{Signed February 2015.}
  , entry "[Crestron Summum Bonum Award for Excellence in Teaching](http://www.crestron.com/about/awards/summum_bonum_awards/)" (march 2014)

  , entry "[NSF Grant DUE--1245433](http://www.nsf.gov/funding/pgm_summ.jsp?pims_id=5741)" (2013 ~> 2016)
      & note [rich|\$180k for building online textbooks.|]

  , entry "[ODEE, eLearning Professional Development Grant](http://odee.osu.edu/odee-grants/pd-grant-application)" (september 5 2013)

  , entry "[The STEAM Factory, OSU Outreach and Engagement Impact Grant](http://outreachgrants.osu.edu/)" (2013)

  , entry "[“Steal My Idea” Presentation Winner](http://digitalunion.osu.edu/2013/04/10/innovate-2013-the-results-are-in/)" (march 27 2013)

  , entry "[NSF Graduate Research Fellowship](http://www.nsfgrfp.org)" (2003 ~> 2008)

  , entry "McCormick Fellowship, University of Chicago" (2003 ~> 2005)

  , entry "[Palfrey Exhibition](http://www.fas.harvard.edu/~secfas/prize_descriptions.htm), Harvard University" (may 2003)
      & note "Awarded to the most distinguished scholar in the senior class holding a stipendiary scholarship."

  , entry "Wister Prize, Harvard University" (may 2003)
      & note "Awarded to the student with the highest record in mathematics."

  , entry "Robert Fletcher Rogers Prize, Harvard University" (may 2003)
      & note "Awarded to the two students who gave the best talks at the undergraduate mathematics table."

  -- \award{\href{http://isites.harvard.edu/icb/icb.do?keyword=k1985&pageid=icb.page29684}
  , entry "[Certificate of Distinction in Teaching](http://isites.harvard.edu/icb/icb.do?keyword=k1985&pageid=icb.page29684), Derek Bok Center for Teaching and Learning" (fall 2000)
  ]
