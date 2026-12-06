-- | Talks and presentations.
module Fowler.Talks (talks) where

import CV

talks :: [Talk]
talks =
  [ talk "GradeDescent" (october 31 2026)
      & venue "Creating Evidence-Based Resources for the STEM Education Community"
      & place "Ohio Network of College STEM Educators"

  , talk "Assessment with machine learning and LLMs" (january 6 2026)
      & venue "AMS Special Session on 30 Years of WeBWorK: The State and Direction of Online Mathematics Assessment"
      & place "Joint Math Meeting 2026"

  , talk "Topology in Lean and Mathlib" (november 20 2025)
      & venue "Topology Seminar"

  , talk "The (Re)Design of the Ximera Server" (may 13 2025)
      & venue "Ximera Workshop 10"

  , talk "Manifolds in Lean" (january 10 2025)
      & venue "AMS Special Session on Mathematics Informed by Computing"
      & place "Joint Math Meeting 2025"

  , talk "Homotopy Type Theory and Univalence" (november 6 2024)
      & venue "Invitations to Mathematics"

  , talk "Lean for topological spaces and manifolds" (march 6 2024)
      & venue "Workshop at Spring Topology and Dynamics 2024"
      & place "UNC Charlotte"

  -- JMM talk in 2024?
  , talk "Distributed Open Education Network (Doenet)" (january 6 2024)
      & venue "Special Session on Outcomes and Innovations from NSF Undergraduate Education Programs in the Mathematical Sciences"
      & place "Joint Math Meeting 2024"

  , talk "Lessons from the Calculus Knowledge Assessment" (april 19 2023)
      & venue "Florida International University Math Education Seminar"
      & place "Zoom"

  , talk "Calculus coordination and classroom practice at Ohio State" (november 2 2022)
      & venue "St. Louis University Department of Mathematics"
      & place "Zoom"

  , talk "Bitcoin and healthcare" (june 17 2022)
      & venue "David R. Kelly Lecturer in Medical Economics"
      & place "Department of Otolaryngology, Head and Neck Surgery"
      & url "https://medicine.osu.edu/departments/otolaryngology/education/cme/alumni-symposium"

  , talk "Lessons from the Calculus Knowledge Assessment" (april 15 2022)
      & venue "Quantitative Methodology Center"
      & place "Ohio State University"

  , talk "What is mathlib?" (march 9 2022)
      & venue "OSU Radical Pi"

  , talk "Mathematics modeling tasks for calculus" (october 16 2021)
      & venue "Invited CONSACT Address"
      & place "Ohio MAA Section Meeting"
      & url "http://sections.maa.org/ohio/newsletter/Fall2021.pdf"

  , talk "Proofgramming, an introduction to Coq" (september 15 2021)
      & venue "Invitations to Mathematics"
      & place "Ohio State University"
      & url "https://math.osu.edu/"

  , talk "Community Building in Online Courses, Panelist" (may 13 2021)
      & venue "ASC Teaching Forum"
      & place "Ohio State University"
      & url "https://ascode.osu.edu/asc-teaching-forums/community-building-online-courses"

  , talk [rich|Free group actions on $S^n \times S^n$|] (april 20 2021)
      & venue "Topology seminar"
      & place "Ohio State University"
      & url "https://math.osu.edu/"

  , talk "$p$-adic numbers" (january 24 2021)
      & venue "Math Collaboration Group"
      & place "Organized by Aedin Pereira"

  , talk "Some iterative geometry" (october 7 2020)
      & venue "Undergraduate Mathematics Club"
      & place "University of Connecticut"
      & url "https://events.uconn.edu/event/79150/2020-10-07"

  , talk "Moving the Ross Mathematics Program to an online format" (july 13 2020 ~> july 16 2020)
      & venue "CMS COVID-19 Research and Education Meeting"
      & place "Canadian Mathematical Society"
      & url "https://ccrem20.cms.math.ca/"

  , talk "Using Agda as a proof-assistant" (february 19 2020)
      & venue "OSU Radical Pi"

  , talk "Imaginarium presentation: retro math games" (may 17 2019)
      & venue "Innovate, Ohio State University"

  -- online talk to Priya Malhotra's school
  , talk "CAT(0) Square Complexes" (april 22 2019)
      & venue "Wittenberg University, Mathematics Department Colloquium"

  -- Abstract: This interactive talk provides a combinatorial shortcut to
  -- discovering some hyperbolic geometry.  Through a series of handouts,
  -- we'll consider what happens when you glue squares together with five
  -- squares meeting at each vertex, and then we'll work through some
  -- calculations together.  What do the angles in a triangle sum to?  Do
  -- "parallel" lines stay a bounded distance apart?  What do straight
  -- lines even look like?  What do circles look like?  How does enclosed
  -- area relate to the length of the enclosing arc?  Alyssa M. Hoofnagle
  -- <hoofnaglea@wittenberg.edu> (February 08) (recent replied) -Monday
  -- April 22, 3:40-4:30 pm
  , talk "Webinar on Open Educational Resources in Mathematics" (april 10 2019)
      & venue "Ohio Mathematics Initiative, Subgroup 3"

  , talk "Degrees of maps between Lie groups" (march 15 2019)
      & venue "Spring Topology and Dynamics Conference"
      & place "University of Alabama at Birmingham"
      & url "https://www.uab.edu/cas/mathematics/mathnews/stdc"

  , talk "Summer programs in the US: a historical overview" (february 22 2019)
      & venue "Roundtable for Math and Science Summer Programs"
      & place "Simons Center for Geometry and Physics"
      & url "http://scgp.stonybrook.edu/archives/27797"

  , talk "Maximizing Student Outcomes in Flipped Classrooms" (january 19 2019)
      & venue "Project NExT Workshop on Flipped Classroom"
      & place "Joint Mathematics Meeting"
      & url "https://jointmathematicsmeetings.org/meetings/national/jmm2019/2217_projn"

  , talk "Open Resources for the Mathematics Curriculum" (january 17 2019)
      & venue "MAA Poster Session: Projects Supported bythe NSF Division of Undergraduate Education"
      & place "Joint Mathematics Meeting"
      & url "https://jointmathematicsmeetings.org/meetings/national/jmm2019/1145_baltimore_prog.pdf"

  , talk "Putting worksheets on the web with Ximera" (november 28 2018)
      & venue "Math Colloquium, Kent State University"

  , talk "Creating open educational resources as if they were open-source software" (november 2 2018)
      & venue "Reimagining Math Education, Stevens Institute of Technology"

  , talk "Calculus Redesign" (october 5 2018)
      & venue "Strong Start to Finish Kickoff, Greater Columbus Convention Center"

  , talk "Mathematics as collaborative storytelling" (september 23 2018)
      & venue "Mount Leadership Summit, Ohio State University"

  , talk "Ximera Imaginarium Presentation" (may 11 2018)
      & venue "Innovate, Ohio State University"

  , talk "Ongoing calculus reforms in the mathematics department" (february 21 2018)
      & venue "Math Colloquium, Denison University"

  , talk "STEAM-powered mathematics" (february 9 2018)
      & venue "Idea Day"
      & place "Upper Arlington High School"
      & url "https://uaideaday-2018.firebaseapp.com/home"

  , talk "Ongoing calculus reforms in the mathematics department" (february 8 2018)
      & venue "Center for Life Science Education, Graduate Student Seminar, Ohio State University"

  , talk "The STEAM Factory: building a community of engaged academics" (january 25 2018)
      & venue "Community Engagement Conference"
      & place "Ohio State University"
      & url "https://steamfactory.osu.edu/events/community-engagement-conference"

  , talk [rich|Linear actions of $\mathbb{Z}/p \times \mathbb{Z}/p$ on $S^n \times S^n$|] (january 12 2018)
      & venue "AMS Contributed Paper Session on Topology and Geometry"
      & place "Joint Mathematics Meeting"
      & url "http://jointmathematicsmeetings.org/meetings/national/jmm2018/2197_progfull.html"

  , talk "Using CuratedCourses to match OER to other OER." (january 12 2018)
      & venue "MAA Session on The Advancement of Open Educational Resources"
      & place "Joint Mathematics Meeting"
      & url "http://jointmathematicsmeetings.org/meetings/national/jmm2018/2197_progfull.html"

  , talk "Using Ximera to build online interactive math activities" (january 12 2018)
      & venue "SIGMAA on Mathematics Instruction Using the WEB (WEB SIGMAA) Guest Lecture"
      & place "Joint Mathematics Meeting"
      & url "http://jointmathematicsmeetings.org/meetings/national/jmm2018/2197_progfull.html"

  , talk "Open Resources for the Mathematics Curriculum" (january 11 2018)
      & venue "Poster Session: Projects Supported by the NSF Division of Undergraduate Education"
      & place "Joint Mathematics Meeting"
      & url "http://jointmathematicsmeetings.org/meetings/national/jmm2018/2197_progfull.html"

  , talk "The Calculus Knowledge Assessment: an open-source instrument for measuring learning gains in calculus courses" (january 10 2018)
      & venue "Session on the Scholarship of Teaching and Learning in Collegiate Mathematics"
      & place "Joint Mathematics Meeting"
      & url "http://jointmathematicsmeetings.org/meetings/national/jmm2018/2197_progfull.html"

  , talk "Flipping your Mathematics Course using Open Educational Resources" (january 10 2018 ~> january 12 2018)
      & venue "Minicourse"
      & place "Joint Mathematics Meeting"
      & url "http://jointmathematicsmeetings.org/meetings/national/jmm2018/2197_progfull.html"

  , talk "Ongoing calculus reforms in the mathematics department" (december 19 2017)
      & venue "Research Initiatives on Student Progress, Ohio State University"

  , talk "Using Ximera to build online interactive math activities" (december 10 2017)
      & venue "Canadian Math Society, Winter 2017 Meeting, Digital Assets in Math Eduation and Outreach"
      & place "University of Waterloo"
      & url "https://cms.math.ca/Events/winter17/abs/uda"

  , talk "Talking Points" (november 3 2017)
      & venue "Ohio Math Initiative"
      & place "Ohio State University"
      & url "https://www.ohiohighered.org/math/meetings"

  , talk "Communications Strategy" (october 26 2017)
      & venue "External Advisory Board"
      & place "Ohio State University"

  , talk "Ohio Math Initiative and its math pathways" (october 2 2017)
      & venue "Engineering faculty focus group"
      & place "Ohio Department of Higher Education"

  , talk "word2vec: representing English words as vectors" (october 18 2017)
      & venue "OSU Radical Pi"

  , talk "Folding paper and other math stories" (september 7 2017)
      & venue "Columbus Science Pub"
      & place "Backstage Bistro"
      & url "https://steamfactory.osu.edu/events/columbus-science-pub-folding-paper-and-other-math-stories-dr.-jim-fowler"

  , talk "CoCalc and SageMath in service of Ximera" (august 23 2017)
      & venue "Sage Days: Opening Workshop for a Year of Coding Sprints"
      & place "University of Minnesota"
      & url "https://www.ima.umn.edu/2017-2018.2/W8.21-25.17"

  -- erdos-pitch?
  , talk "Ximera: Collaboratively teaching calculus with online tools" (may 20 2017)
      & venue "Ohio PKAL"
      & place "The University of Findlay"
      & url "https://www.aacu.org/pkal/regional/ohio/2017-resources"

  , talk "Ximera" (may 8 2017)
      & venue "Collaboration and Commercialization Summit organized by the Ohio State College of Arts and Sciences"

  , talk "Multiple interventions for success in calculus" (april 21 2017)
      & venue "Colloquium"
      & place "Wright State University"
      & url "https://www.wright.edu/sites/www.wright.edu/files/uploads/2017/Apr/event/Abstract Fowler 04212017.pdf"

  , talk "Calculus and OMI Update" (april 20 2017)
      & venue "External Advisory Board"
      & place "Ohio State University"

  , talk "What is Random?" (april 6 2017)
      & venue "COSI After Dark"
      & place "Columbus, Ohio"
      & url "https://github.com/kisonecat/what-is-random"

  -- organized by Hannah Alpert
  , talk "Overview of 3-manifold topology" (march 3 2017)
      & venue "Reading seminar on Agol, Kahn, Markovic, Wise"

  -- this was at Ohio State though
  , talk "Ohio Math Initiative and its math pathways" (february 7 2017)
      & venue "Business Cluster Faculty Panel"
      & place "Ohio Department of Higher Education"

  , talk "Calculus Re-design at Ohio State University" (january 20 2017)
      & venue "Ohio Mathematics Chairs/Leads Network Meeting"
      & place "Ohio State University"

  , talk "Mystery in Mathematics: Diffie-Hellman Key Exchange" (january 13 2017)
      & venue "Creative Mornings"
      & place "SparkSpace Columbus"
      & url "https://creativemornings.com/talks/jim-fowler/1"

  , talk "Find, Review, Promote: CuratedCourses aligns OER to the course syllabus." (january 7 2017)
      & venue "Session on The Advancement of Open Educational Resources"
      & place "Joint Mathematics Meeting"
      & url "http://jointmathematicsmeetings.org/meetings/national/jmm2017/2180_program_saturday.html"

  , talk "Flipping your Linear Algebra Course using Open Educational Resources" (january 4 2017 ~> january 6 2017)
      & venue "Minicourse"
      & place "Joint Mathematics Meeting"
      & url "https://jointmathematicsmeetings.org/meetings/national/jmm2017/2180_progfull.html"

  , talk "Ximera: Collaboratively teaching calculus with online tools" (december 2 2016)
      & venue "Colloquium"
      & place "Colorado State University"

  , talk [rich|Linear actions of $\mathbb{Z}/p \times \mathbb{Z}/p$ on $S^n \times S^n$|] (december 2 2016)
      & venue "Rocky Mountain Algebraic Combinatorics Seminar"
      & place "Colorado State University"

  , talk "State of Online Teaching of College Level Mathematics in Ohio" (october 28 2016 ~> october 29 2016)
      & venue "MAA Section Meeting"
      & place "College of Wooster"
      & url "http://ohiomaafall2016.blogspot.com/"

  , talk "Ximera: open source texts for the open web" (october 14 2016)
      & venue "Committee on the Advancement of the Learning of Calculus 2"
      & place "University of Minnesota"
      & url "http://math.umn.edu/conferences/calculus-innovation-2016/"

  , talk "Calculus Redesign at Ohio State" (september 30 2016)
      & venue "External Advisory Board"
      & place "Ohio State University"

  , talk "Collaboratively Teaching Calculus with Online Tools" (may 20 2016)
      & venue "Keynote"
      & place "eCOTS Regional Conference"
      & url "https://u.osu.edu/ecots2016/agenda/"

  , talk "Ohio's Gateway Mathematics Courses" (april 20 2016)
      & venue "Bridges to Success Workshop"
      & place "Ohio Department of Higher Education, Sharonville Convention Center"
      & url "https://www.ohiohighered.org/B2S"

  , talk "Open and active calculus interventions at Ohio State" (february 23 2016)
      & venue "Gateway to Mathematical Sciences: Lectures on Instruction"
      & place "Michigan State University"
      & url "https://prime.natsci.msu.edu/news-and-events/news/gateway-to-mathematical-sciences-lectures-on-instruction/"

  , talk "Discussion of Active Learning in Calculus Courses" (january 22 2016)
      & venue "Ohio Mathematics Chairs/Leads Network Meeting"
      & place "Ohio State University"
      & url "https://www.ohiohighered.org/sites/ohiohighered.org/files/uploads/transfer/news/2016/OATN-News_jan2016_FINAL.pdf"

  , talk "An Introduction to Ximera" (november 13 2015 ~> november 14 2015)
      & venue "Precalculus and Calculus Innovation Workshop"
      & place "Northwestern University"
      & url "http://math.umn.edu/conferences/calculus-innovation/"

  , talk "Ximera: Collaboratively Develop Interactive Online Content" (october 23 2015 ~> october 24 2015)
      & venue "Ohio MAA Section CONSACT Workshop"
      & place "Capital University"
      & url "http://sections.maa.org/ohio/"

  , talk "Use Ximera to collaborate on open and interactive texts" (october 8 2015 ~> october 9 2015)
      & venue "Unizin Innovation Summit"
      & place "Grapevine, Texas"
      & url "http://unizin.org/2015/10/unizin-innovation-summit-a-summary/"

  , talk "Projective Planes" (october 2 2015)
      & venue "Minnesota State University, Mankato"

  , talk "What's in it for the Professor?  A discussion on instructor impact." (march 2015)
      & venue "Coursera Partners Conference"
      & place "Newport Beach, California"
      & url "https://conference.coursera.org/"

  , talk "High-dimensional unknotting, Part 1" (december 3 2014)
      & venue "Invitations to Mathematics"

  , talk "High-dimensional unknotting, Part 2" (december 8 2014)
      & venue "Invitations to Mathematics"

  , talk "Shor's algorithm" (november 18 2014)
      & venue "OSU Quantum Topology Group"

  , talk "Rational projective planes" (november 11 2014)
      & venue "IUPUI Modern Analysis and Geometry Seminar"
      & place "Indianapolis, Indiana"
      & url "http://math.iupui.edu/events/tba-66"

  , talk "Humanity of Calculus" (november 7 2014)
      & venue "TEDx Columbus"
      & place "Riffe Center, Columbus, Ohio"
      & url "https://www.youtube.com/watch?v=zOhwlYO9QNA"

  , talk "Aspherical manifolds that cannot be triangulated" (april 19 2014)
      & venue "Midwest Topology Seminar"
      & place "Indianapolis, Indiana"
      & url "http://www.iupui.edu/~mtopsem/"

  , talk "Reaching Online Learners: Being Smart Isn't Enough" (march 3 2014 ~> march 6 2014)
      & venue "SXSWedu"
      & place "Austin, Texas"
      & url "http://sxswedu.com/conference/sessions"

  , talk "Computing in topology and student learning" (january 28 2014)
      & venue "Job Talk"

  , talk "Turbocharging Our MOOCs with Mooculus" (october 15 2013 ~> october 18 2013)
      & venue "EDUCAUSE"
      & place "Anaheim, California"
      & url "http://www.educause.edu/annual-conference/2013/turbocharging-our-moocs-mooculus"

  , talk "Plenary lecture on Desargues' theorem" (october 5 2013)
      & venue "Undergraduate Mathematics Symposium"
      & place "University of Illinois at Chicago"
      & url "http://www.math.uic.edu/ums/"

  , talk "E-Learning and the MOOCS at OSU" (september 26 2013)
      & venue "OSURA"
      & place "Columbus, Ohio"
      & url "http://hr.osu.edu/osura/"

  , talk "Hyperbolic knots and their volumes" (september 10 2013)
      & venue "OSU Quantum Topology Group"

  , talk "Numeric methods in topology" (november 13 2012)
      & venue "OSU Topology Seminar"

  , talk "Manifolds realizing rational homotopy types" (october 20 2012 ~> october 21 2012)
      & venue "AMS Special Session on Interactions Between Geometry and Topology"
      & place "AMS Fall Central Sectional Meeting"
      & url "http://www.ams.org/meetings/sectional/2201_progfull.html"

  , talk "Rational projective planes" (march 22 2012 ~> march 24 2012)
      & venue "Spring Topology and Dynamics Conference"
      & place "Universidad Nacional Autonoma de México"
      & url "http://www.matem.unam.mx/STDC2012/"

  , talk "Poincaré duality groups" (december 11 2011 ~> december 17 2011)
      & venue "Stratified Spaces: Joining Analysis, Topology and Geometry"
      & place "Mathematisches Forschungsinstitut Oberwolfach"
      & url "http://www.mfo.de/occasion/1150"

  , talk "Remarks on rational homology manifolds" (may 30 2011 ~> june 3 2011)
      & venue "Conference in Geometric Group Theory and related topics"
      & place "The Ohio State University"
      & url "http://www.math.osu.edu/~math-indira/lastweek.html"

  , talk "Weighted algebraic topology" (may 16 2011 ~> may 21 2011)
      & venue "Geometrical methods in high-dimensional topology"
      & place "The Ohio State University"
      & url "http://www.math.osu.edu/~lafont.1/HighDimTopConf.html"

  , talk "Projective Planes" (april 20 2011)
      & venue "OSU Radical Pi"

  , talk "CAT(0) square complexes" (april 17 2011)
      & venue "OSU Math Circle"

  , talk [rich|$\mathcal B$-bounded finiteness|] (march 17 2011 ~> march 19 2011)
      & venue "Spring Topology and Dynamics Conference"
      & place "The University of Texas at Tyler"
      & url "http://www.uttyler.edu/math/conferences/stdc/"

  , talk [rich|$\mathcal B$-bounded finiteness|] (march 31 2011)
      & venue "University of Michigan"

  , talk [rich|$\mathcal B$-bounded finiteness|] (february 15 2011)
      & venue "OSU Topology Seminar"

  , talk "A first talk on surgery" (october 5 2010)
      & venue "OSU Topology Seminar"

  , talk "Rational Poincaré duality groups and controlled symmetric signature" (june 10 2010 ~> june 12 2010)
      & venue "Workshop in Geometric Topology"
      & place "Colorado College"
      & url "http://faculty1.coloradocollege.edu/~ftinsley/Topology2010/"

  , talk "Rational Poincaré duality groups and controlled symmetric signature" (march 18 2010 ~> march 20 2010)
      & venue "Spring Topology and Dynamics Conference"
      & place "Mississippi State University"
      & url "http://www2.msstate.edu/~fabel/sptop10a"

  , talk "Rational Poincaré duality and controlled symmetric signature" (march 4 2010)
      & venue "University of Notre Dame"

  , talk "Rational Poincaré duality and controlled symmetric signature" (march 2 2010)
      & venue "OSU Topology Seminar"

  , talk "Dividing a square into triangles of equal-area" (january 13 2010)
      & venue "OSU Radical Pi"

  , talk "Rational Poincaré duality groups" (november 24 2009)
      & venue "OSU Topology Seminar"

  , talk "Rational Poincaré duality groups" (march 22 2009 ~> march 24 2009)
      & venue "Ferryfest"
      & place "University of Chicago"
      & url "http://www.math.uchicago.edu/~shmuel/ferryfest.pdf"

  , talk "Lattices with torsion and rational homology manifolds" (september 8 2008 ~> september 12 2008)
      & venue "Topology of Stratified Spaces"
      & place "Mathematical Sciences Research Institute"
      & url "http://www.msri.org/calendar/workshops/WorkshopInfo/469/show_workshop"

  , talk "Double suspensions of homology spheres" (may 20 2008)
      & venue "Farb and Friends Student Seminar"

  , talk [rich|The $\alpha$-approximation theorem|] (november 4 2008)
      & venue "Farb and Friends Student Seminar"

  , talk "Quaternionic toric varieties" (april 4 2008)
      & venue "Farb and Friends Student Seminar"

  , talk "Hyperbolization of polyhedra" (march 7 2008)
      & venue "Farb and Friends Student Seminar"

  , talk "Classifying high-dimensional manifolds" (october 12 2007)
      & venue "Farb and Friends Student Seminar"

  , talk "Wall's finiteness obstruction" (september 27 2007)
      & venue "Algebraic Topology Proseminar"

  , talk "Introduction to Surgery" (may 29 2007)
      & venue "Algebraic Topology Proseminar"

  , talk [rich|PL-unknotting of codimension $\geq 3$ knots|] (may 11 2007)
      & venue "Farb and Friends Student Seminar"

  , talk "Building Aspherical Manifolds via Davis' Construction" (january 25 2007)
      & venue "Farb and Friends Student Seminar"

  , talk "Approximating $L^2$ invariants by finite-dimensional analogues" (november 22 2006)
      & venue "$L^2$ Seminar"

  , talk "Algebraic topology and distributed computing" (november 2 2006)
      & venue "Applied algebraic topology seminar"

  -- I also gave a talk on Rochlin's theorem in eminar
  -- I also gave this talk in proseminar
  , talk "The $h$-cobordism theorem" (march 7 2005)
      & venue "Shmuel's Student Seminar"

  , talk "Wall's finiteness obstruction" (november 23 2004)
      & venue "Algebraic Topology Proseminar"

  , talk "$2$-adics and equidissections of squares" (november 16 2004)
      & venue "Pizza Seminar"

  , talk "Introduction to characteristic classes" (october 19 2004)
      & venue "Algebraic Topology Proseminar"

  , talk "Dissecting squares into equal-area triangles" (october 15 2002)
      & venue "Harvard Mathematics Table"

  , talk "Bounding the volume of hyperbolic 3-manifolds" (october 23 2001)
      & venue "Harvard Mathematics Table"

  , talk "Clean geodesic journeys through hyperbolic manifolds" (august 3 2001)
      & venue "MAA MathFest"
      & place "Madison, Wisconsin"
      & url "http://www.maa.org/sites/default/files/pdf/abstracts/mf2001-studentbook.pdf"

  , talk "Functions growing faster than any computable function" (december 12 2000)
      & venue "Harvard Mathematics Table"
  ]
