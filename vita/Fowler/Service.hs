-- | Professional activities and service.
module Fowler.Service (service) where

import CV

service :: [Entry]
service =

  -- \section*{Professional activities and service}
  -- \newcommand{\service}[2]{\subsubsection*{\textbf{#1}\hfill\textbf{#2}}}
  -- referee for PRIMUS September 2020
  [ entry "Department of Mathematics, Vice Chair for Undergraduate Studies" (since (autumn 2023))

  , entry "Department of Mathematics, Executive Committee" (since (autumn 2023))

  , entry "Department of Mathematics, Undergraduate Recruitment Committee, Chair" (since (autumn 2023))

  , entry "Department of Mathematics, Communications Committee, Chair" (since (autumn 2026))

  , entry "Department of Mathematics, Communications Committee" (2020 ~> 2026)
      & also (2017 ~> 2018)

  , entry "Department of Mathematics, Rosenblatt Lecture Selection Committee" (since (autumn 2025))

  , entry "Department of Mathematics, faculty mentor for assistant professors" (since (autumn 2024))

  , entry "Department of Mathematics, Undergraduate Honors Committee" (since (autumn 2021))

  , entry "Department of Mathematics, Graduate Student Mentoring" (since (autumn 2020))

  , entry "Department of Mathematics, Education track coordinator and advisor" (since (autumn 2019))

  , entry "Department of Mathematics, Teacher Education Committee" (since (autumn 2019))

  , entry "Department of Mathematics, Math Advisory Board Committee" (since (autumn 2018))

  , entry "The Ohio State University, Committee on Academic Technology (CAT), Chair" (2026 ~> 2027)

  , entry "The Ohio State University, Committee on Academic Technology (CAT)" (2024 ~> 2027)

  , entry "The College Mathematics Journal, Associate Editor" (since 2024)

  , entry "arXiv, moderator for math.AT" (since 2023)

  , entry "arXiv, moderator for math.KT" (2024 ~> 2025)

  , entry "Ohio Section of the MAA, Committee on Curriculum (CONCUR), Chair" (since (april 2024))

  , entry "AMS Award for Impact on Teaching and Learning of Mathematics Selection Committee" (february 2025 ~> january 2029)

  , entry "AMS Young Scholars Awards Selection Committee" (july 2024 ~> june 2027)

  , entry "AMS Young Scholars Awards Selection Committee, Chair" (july 2025 ~> june 2026)

  , entry "Department of Mathematics, Advisory Committee, ex officio" (2023 ~> 2026)

  , entry "Department of Mathematics, Zassenhaus Lecture Selection Committee" (2023 ~> 2025)

  , entry "The Ohio State University, Committee on Academic Misconduct (COAM)" (2021 ~> 2024)

  , entry "Department of Mathematics, Undergraduate Studies Committee, Chair" (2022 ~> 2023)

  , entry "Department of Mathematics, Undergraduate Studies Committee" (2020 ~> 2022)

  , entry "Department of Mathematics, Advisory Committee" (2020 ~> 2022)

  , entry "Department of Mathematics, Calculus Academic Coordinator" (2020 ~> 2022)

  , entry "Department of Mathematics, Service Instruction Subcommittee, Chair" (2019 ~> 2020)

  , entry "Department of Mathematics, Graduate Recruitment Committee (Math for Educators MMS)" (2014 ~> 2019)

  , entry "[Ohio Math Initiative](https://www.ohiohighered.org/math), Subgroup 3 Co-lead" (since 2014)

  , entry "Ohio Mathematics Initiative, Subgroup 3: Communications, member" (since 2014)

  , entry "Spring Topology and Dynamics Conference, Steering Committee" (since 2016)

  , entry "Spring Topology and Dynamics Conference, Geometric Topology special session organizer, UNC Charlotte" (march 6 2024 ~> march 9 2024)

  -- https://www.simonsfoundation.org/event/mps-conference-on-quantitative-topology-and-related-areas/
  , entry "Simons Foundation, MPS Conference on Quantitative Topology and Related Areas, organizer" (february 21 2024 ~> february 23 2024)

  , entry "AMS Arnold Ross Lecture Series Committee, Chair" (february 2022 ~> january 2024)

  , entry "AMS Arnold Ross Lecture Series Committee" (february 2021 ~> january 2024)

  , entry "[Organize American Institute of Mathematics workshop on interactive assessments in open source textbooks](https://aimath.org/workshops/upcoming/interacttextbook/)" (december 9 2019 ~> december 13 2019)

  , entry "The Ohio State University, [STEAM Factory](https://steamfactory.osu.edu/), Founding Director, Executive Director" (2012 ~> 2019)

  , entry "The Ohio State University, Office of Distance Education and eLearning, video conferencing product evaluation" (august 2018 ~> january 2019)

  , entry "The Ohio State University, Intellectual Property, Patents, and Copyrights Committee, Chairperson" (august 2018 ~> june 2019)

  , entry "The Ohio State University, Committee on Distance Education, Libraries, Information Technology, Chairperson" (august 2017 ~> june 2018)

  , entry "Spring Topology and Dynamics Conference, Geometric Topology special session organizer, Baylor University" (march 10 2016 ~> march 13 2016)

  , entry "Spring Topology and Dynamics Conference, Geometric Topology special session organizer, Bowling Green" (may 14 2015 ~> may 16 2015)

  , entry "The Ohio State University, Committee on Distance Education, Libraries, Information Technology" (2014 ~> 2022)

  -- when did this end exactly?
  , entry "The Ohio State University, Distance Education Steering Committee" (2014 ~> spring 2015)

  , entry "The Ohio State University, Innovate Conference Advisory Committee" (autumn 2014 ~> spring 2015)

  , entry "The Ohio State University, ODEE Impact Grant review committee" (autumn 2014)

  , entry "The Ohio State University, New Media in the Classroom" (autumn 2014)

  , entry "The Ohio State University, Intellectual Property, Patents, Copyright Senate Committee Chairperson" (august 2015 ~> june 2016)

  , entry "The Ohio State University, Intellectual Property, Patents, Copyright Senate Committee" (2013 ~> 2019)

  , entry "The Ohio State University, Data Analysis Hiring Committee" (2013)

  , entry "The Ohio State University, [Special Year in Geometry and Topology](http://www.math.osu.edu/~math-indira/SGGT.html), Proceedings Co-editor" (2013 ~> 2017)

  , entry "Department of Mathematics, eLearning Committee" (2012 ~> 2017)
      & note "Organized technology enhanced lectures and built [mooculus.osu.edu](https://mooculus.osu.edu/)."

  -- STEAM Panel at Wizard World Comic Con – July 30, 2016 STEAM Factory
  -- member Paul M. Sutter (Visiting Postdoctoral Scholar, Department of
  -- Astrophysics) hosted a panel at the Wizard World Comic Con on "The
  -- science behind the comics." The panel discussed the plausibility of
  -- various superheroes, the economic impact of all-powerful fights, and
  -- the cultural connection to comics over the decades! The panel also
  -- included fellow STEAM members Robert Pyatt, Lauren Jones, and Jim
  -- Fowler.
  , entry "[The Ohio State University, Topology Seminar Co-Coordinator](http://www.math.osu.edu/~fowler.291/topology/)" (2010 ~> 2019)

  , entry "Ohio Board of Regents, Ohio Textbook Affordability Summit, Faculty Panelist" (september 27 2013)

  , entry "National Science Foundation, [INGenIOuS](http://www.ingeniousmathstat.org/), [Faculty Panelist](http://www.ingeniousmathstat.org/pdfs/INGenIOuS-Technology-and-MOOCs.pdf)" (may 30 2013)

  , entry "The Ohio State University, [Innovate Conference](http://digitalfirst.osu.edu/innovate2013/sessions-list/16), MOOC Panelist" (march 26 2013)

  , entry "The Ohio State University, [University Center for the Advancement of Teaching](http://ucat.osu.edu/participate/events/expanding-the-student-learning-experience-capitalize-on-your-time-together-hyflex-and-flipped-models), Faculty Panelist" (february 20 2013)

  , entry "The Ohio State University, [Special Year in Geometry and Topology](http://www.math.osu.edu/~math-indira/SGGT.html), Graduate Student Seminar Organizer" (2010 ~> 2011)

  , entry "University of Chicago, Directed Reading Program, Committee Member" (2006 ~> 2009)
      & note "Paired undergraduates with graduate student mentors; organized undergraduate talks; designed database-driven website to monitor students' progress."

  , entry "University of Chicago, [Center for Teaching and Learning](http://teaching.uchicago.edu/), Panelist" (september 2007)
      & also (september 2008)
      & note "Moderated a large-group discussion of teaching issues, including initial course design, midquarter course changes, assessment techniques, lecturing styles."
  -- add cryptocurrency club
  -- section('Professional memberships')
  -- AMS
  ]
