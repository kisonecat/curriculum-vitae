-- | Conferences and workshops attended (without speaking).
module Fowler.Conferences (attended) where

import CV

attended :: [Event]
attended =
  [ event "Open-source cyberinfrastructure supporting mathematics research" "American Institute of Mathematics" (december 4 2023 ~> december 8 2023)
      & url "https://aimath.org/workshops/upcoming/cyberinfrastructure/"

  , event "Ohio OER Grant Summit" "North Central State College" (october 19 2017)
      & url "http://affordablelearning.ohiolink.edu/blog/the-ohio-oer-grant-summit-kickoff-event-thursday-october-19"

  , event "Making Sense of the Future of Learning" "KnowledgeWorks" (may 24 2016 ~> may 25 2016)
      & url "https://knowledgeworks.org/future-learning"

  , event "Spring Topology and Dynamics Conference" "Baylor University" (march 10 2016 ~> march 13 2016)
      & url "http://sites.baylor.edu/topology-conference/"

  , event "Spring Topology and Dynamics Conference" "Bowling Green State University" (may 14 2015 ~> may 16 2015)
      & url "http://personal.bgsu.edu/~xiex/STDC2015.html"

  , event "Transforming Post-Secondary Education in Mathematics" "University of Chicago" (september 19 2015 ~> september 20 2015)
      & url "http://www.tpsemath.org/chicago2015"

  , event "Sage Education Days 5" "University of Washington" (june 19 2013 ~> june 21 2013)
      & url "http://wiki.sagemath.org/education5"

  , event "Workshop on High Dimensional Topology" "University of Notre Dame" (december 8 2012 ~> december 9 2012)
      & url "http://mypage.iu.edu/~qkhan/conference/"

  , event "Singularities in Geometry and Topology" "Courant Institute of Mathematical Sciences" (march 17 2008 ~> march 20 2008)
      & url "http://www.math.uchicago.edu/~shmuel/Cappelliday"

  -- AMS 2008 Spring Eastern Meeting
  , event "AMS Special Session on Geometric Topology" "Courant Institute of Mathematical Sciences" (march 15 2008 ~> march 16 2008)
      & url "http://www.math.binghamton.edu/marco/08amsss.html"

  , event "Topological and Geometric Rigidity" "Banff International Research Station" (july 29 2007 ~> august 3 2007)
      & url "http://www.birs.ca/birspages.php?task=displayevent&event_id=07w5094"

  , event "Problems in Geometric Group Theory" "American Institute of Mathematics" (april 23 2007 ~> april 27 2007)
      & url "http://www.aimath.org/pastworkshops/geomgpthy.html"

  , event "Nil Phenomena in Topology" "Vanderbilt University" (april 14 2007 ~> april 15 2007)
      & url "http://www.math.vanderbilt.edu/~hughescb/Nil07.htm"

  , event "Introductory Workshop on Computational Application of Algebraic Topology" "Mathematical Sciences Research Institute" (september 5 2006 ~> september 8 2006)
      & url "http://www.msri.org/calendar/workshops/WorkshopInfo/378/show_workshop"

  , event "Conference on Geometric Group Theory" "Centre de recherches mathématiques" (july 3 2006 ~> july 14 2006)
      & url "http://www.crm.umontreal.ca/Geometric06/index_e.html"

  , event "Workshop on Group Actions and Rigidity" "University of Hawaii, Manoa" (march 20 2006 ~> march 22 2006)
      & url "http://www.math.hawaii.edu/~erik/workshops/2006_March/scientific.html"

  , event "Ricci Flow, 3-manifolds, and Geometry" "Clay Mathematics Institute" (june 20 2005 ~> july 15 2005)
      & url "http://www.claymath.org/programs/summer_school/2005/"

  , event "Submanifolds, Singular Varieties and Stratified Spaces" "Courant Institute of Mathematical Sciences" (march 13 2005 ~> march 16 2005)
      & url "http://www.cims.nyu.edu/events/special/geomfest05/"

  , event "Braids, Links, and Mapping Class Groups" "Columbia University" (march 15 2005 ~> march 20 2005)
      & url "http://www.math.columbia.edu/~jb/mar05_conf/"

  , event "Conference on Low-dimensional topology" "University of Virginia" (december 15 2004 ~> december 19 2004)
      & url "http://www.math.virginia.edu/TopologyConf/"
  ]
