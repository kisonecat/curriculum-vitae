-- | Appointments and teaching.
module Fowler.Positions (positions) where

import CV

positions :: [Position]
positions =
  [ appointment "Professor" "The Ohio State University" (since 2026)

  , appointment "Associate Professor" "The Ohio State University" (2020 ~> 2026)
      & note "Mathematics 3345H: Honors Foundations of Higher Mathematics"
      & note "Mathematics 4345: Formal Proof"
      & note "Mathematics 5520H: Honors Linear Algebra and Differential Equations"
      & note "Mathematics 5522H: Honors Complex Analysis"
      & note "Mathematics 4182H: Honors Analysis II"
      & note "Mathematics 6802: Algebraic Topology II"
      & note "Mathematics 6701: Differentiable Manifolds"
      & note "Mathematics 6702: Differentiable Geometry"
      & note "Mathematics 7851: Differentiable Topology"
      & note "Independent study courses on category theory, differential topology, homotopy type theory, geometric group theory."

  , appointment "Ross Mathematics Program" "Ross Mathematics Foundation" (since (summer 2019))

  , appointment "Assistant Professor" "The Ohio State University" (2014 ~> 2020)
      & note "Mathematics 5520H: Honors Linear Algebra and Differential Equations"
      & note "Mathematics 2162.02: Accelerated Calculus II for Honors Engineers"
      & note "Mathematics 5801: General Topology and Knot Theory"
      & note "Mathematics 2153: Calculus 3"
      & note "Mathematics 2568: Linear Algebra."

  , appointment "Ross Mathematics Program" "The Ohio State University" (summer 2010 ~> 2018)
      & note "Taught the number theory course; ran a number theory recitation for high school students; taught a piecewise-linear topology course for undergraduate and high school students."

  , appointment "Data science bootcamp, instructor" "Erdős Institute" (may 2019)

  , appointment "Program Manager" "The Ohio State University" (2013 ~> 2014)
      & note "Mathematics 2568: Linear Algebra."
      & note "[Calculus Two MOOC on Coursera (23k student enrollments).](https://www.coursera.org/course/sequence)"
      & note "[Multivariable calculus MOOC on Coursera (11k student enrollments).](https://www.coursera.org/course/m2o2c2)"

  , appointment "Lecturer" "The Ohio State University" (2012 ~> 2013)
      & note "[Calculus One MOOC on Coursera](https://www.coursera.org/course/calc1) (87k student enrollments)."
      & note "[iTunesU Calculus One](https://itunes.apple.com/us/course/calculus-one/id660718824) (ranked #1 in Summer 2013; 37k subscribers)."
      & note "Mathematics 1151: Calculus I."
      & note "Mathematics 1161: Accelerated Calculus I."
      & note "Mathematics 1181: Honors Calculus I."

  , appointment "Zassenhaus Assistant Professor" "The Ohio State University" (2009 ~> 2012)
      & note "Mathematics 151: Calculus and Analytic Geometry I."
      & note "Mathematics 153: Calculus and Analytic Geometry III."
      & note "Mathematics 254 and 254.02: Calculus and Analytic Geometry IV."
      & note "Mathematics 660: Introductory Complex Analysis."
      & note "Mathematics 953: Topics in Topology"
      & note "Mathematics 345: Foundations of Higher Mathematics"
      & note "Mathematics 758: Algebraic Topology: Cohomology"
      & note "Mathematics 765: Smooth Manifolds"

  , appointment "[Directed Reading Program](http://www.math.uchicago.edu/~drp/), Mentor" "University of Chicago" (2004 ~> 2009)
      & note "Mentored undergraduate projects on automatic groups, geometric group theory, combinatorial game theory, piecewise-linear topology, knot theory, stochastic processes."

  , appointment "Polk Brothers Program" "University of Chicago" (2005 ~> 2009)
      & note "Taught middle school students in small groups and whole-classroom settings; assisted Chicago public school teachers with pedagogy and their study of mathematics."

  , appointment "Graduate Student Lecturer" "University of Chicago" (2005 ~> 2006)
      & also (2008 ~> 2009)
      & note "Mathematics 131--133: Elementary Functions and Calculus."
      & note "Mathematics 153: Calculus."
      & note [rich|Mathematics 204--205: Inquiry-based learning (Moore method); analysis in $\mathbb{R}^n$.|]

  -- Mathematics 204--205: Inquiry-based learning (Moore method); analysis in $\R^n$. \\
  -- Mathematics 153: Calculus. \\
  -- Mathematics 131--133: Elementary functions and calculus.
  -- Mathematics 131: Elementary Functions and Calculus I. \\
  -- Mathematics 132: Elementary Functions and Calculus II. \\
  -- Mathematics 133: Elementary Functions and Calculus III.
  -- Mathematics 131--133: Elementary Functions and Calculus I--III.
  , appointment "College Fellow" "University of Chicago" (2004 ~> 2005)
      & note [rich|Mathematics 203--205: Analysis in $\mathbb{R}^n$.|]

  -- Mathematics 205: Analysis in $\R^n$, I.  Mentor: S.~Webster. \\
  -- Mathematics 203: Analysis in $\R^n$, II.  Mentor: E.~Cheng. \\
  -- Mathematics 204: Analysis in $\R^n$, III.  Mentor: E.~Kirr.
  , appointment "Research Experience for Undergraduates, Mentor" "University of Chicago" (summer 2004)
      & also (summer 2006)
      & also (summer 2007)

  , appointment "Undergraduate Lie Theory Seminar" "University of Chicago" (fall 2006)

  -- need flavor text
  , appointment "Mentor" "[Canada/USA Mathcamp](http://www.mathcamp.org/)" (summer 2004)
      & also (summer 2005)
      & note "Taught and mentored high school students in topics including piecewise-linear topology, quaternions, knots and links, game theory, projective geometry, $p$-adic numbers."

  , appointment "[Warm Up Program](http://www.math.uchicago.edu/womp/), Lecturer" "University of Chicago" (september 2005)
      & note "Lectured in a mini-course reviewing point-set topology for incoming graduate students."

  , appointment "Course Assistant" "Harvard University" (2000 ~> 2003)
      & note "Graded homework and ran weekly recitation sessions for multivariable calculus and linear algebra, representation theory, algebraic topology."
  ]
