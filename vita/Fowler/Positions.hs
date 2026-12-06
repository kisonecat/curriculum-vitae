-- | Appointments and teaching.
module Fowler.Positions (positions) where

import CV

positions :: [Position]
positions =
  [ appointment "Professor" "The Ohio State University" (since 2026)
      & note "Mathematics 5520H: Honors Linear Algebra and Differential Equations (Autumn~2026)"

  , appointment "Associate Professor" "The Ohio State University" (2020 ~> 2026)
      & note "Mathematics 3345H: Honors Foundations of Higher Mathematics (Spring~2023)"
      & note "Mathematics 4182H: Honors Analysis II (Spring~2026)"
      & note "Mathematics 4345: Formal Proof (Autumn~2023)"
      & note "Mathematics 5520H: Honors Linear Algebra and Differential Equations (Autumn~2024; Autumn~2025, two sections)"
      & note "Mathematics 5522H: Honors Complex Analysis (Spring~2021)"
      & note "Mathematics 6701: Differentiable Manifolds (Autumn~2021)"
      & note "Mathematics 6702: Differentiable Geometry (Spring~2026)"
      & note "Mathematics 6802: Algebraic Topology II (Spring~2022, Spring~2023, Spring~2025)"
      & note "Mathematics 7851: Differentiable Topology (Autumn~2023)"
      & note "Independent study courses on category theory, differential topology, homotopy type theory, geometric group theory."

  , appointment "Ross Mathematics Program" "Ross Mathematics Foundation" (since (summer 2019))

  , appointment "Assistant Professor" "The Ohio State University" (2014 ~> 2020)
      & note "Mathematics 2153: Calculus 3 (Autumn~2016, Autumn~2017)"
      & note "Mathematics 2162.02: Accelerated Calculus II for Honors Engineers (Autumn~2014, Autumn~2015)"
      & note "Mathematics 2568 and 4568: Linear Algebra (Autumn~2016, Spring~2018)"
      & note "Mathematics 5520H: Honors Linear Algebra and Differential Equations (Autumn~2018, Autumn~2019)"
      & note "Mathematics 5801: General Topology and Knot Theory (Autumn~2015)"

  , appointment "Ross Mathematics Program" "The Ohio State University" (summer 2010 ~> 2018)
      & note "Taught the number theory course; ran a number theory recitation for high school students; taught a piecewise-linear topology course for undergraduate and high school students."

  , appointment "Data science bootcamp, instructor" "Erdős Institute" (may 2019)

  , appointment "Program Manager" "The Ohio State University" (2013 ~> 2014)
      & note "Mathematics 2568 and 4568: Linear Algebra (Autumn~2013)"
      & note "[Calculus Two MOOC on Coursera (23k student enrollments).](https://www.coursera.org/course/sequence)"
      & note "[Multivariable calculus MOOC on Coursera (11k student enrollments).](https://www.coursera.org/course/m2o2c2)"

  , appointment "Lecturer" "The Ohio State University" (2012 ~> 2013)
      & note "[Calculus One MOOC on Coursera](https://www.coursera.org/course/calc1) (87k student enrollments)."
      & note "[iTunesU Calculus One](https://itunes.apple.com/us/course/calculus-one/id660718824) (ranked #1 in Summer 2013; 37k subscribers)."
      & note "Mathematics 1151: Calculus I (Spring~2013, Summer~2013)"
      & note "Mathematics 1161: Accelerated Calculus I (Autumn~2012)"
      & note "Mathematics 1181H: Honors Calculus I (Autumn~2012)"

  , appointment "Zassenhaus Assistant Professor" "The Ohio State University" (2009 ~> 2012)
      & note "Mathematics 151: Calculus and Analytic Geometry I (Winter~2012)"
      & note "Mathematics 152: Calculus and Analytic Geometry II (Spring~2012)"
      & note "Mathematics 153: Calculus and Analytic Geometry III (Autumn~2009)"
      & note "Mathematics 254 and 254.02: Calculus and Analytic Geometry IV (Winter~2010, Autumn~2011)"
      & note "Mathematics 345: Foundations of Higher Mathematics (Autumn~2010)"
      & note "Mathematics 660: Introductory Complex Analysis (Summer~2010, Summer~2011)"
      & note "Mathematics 758: Algebraic Topology: Cohomology (Spring~2012)"
      & note "Mathematics 765: Smooth Manifolds (Winter~2011)"
      & note "Mathematics 953: Topics in Topology (Summer~2010)"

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
