-- | The kinds of thing an academic CV lists.
--
-- Each is a small record with a constructor for what is always known
-- and modifiers, applied with '&', for what sometimes is:
--
-- > talk "Manifolds in Lean" (january 10 2025)
-- >   & venue "AMS Special Session on Mathematics Informed by Computing"
-- >   & place "Joint Math Meeting 2025"
--
-- Keeping them as data, rather than formatting them on the spot, is
-- what makes it possible to sort, filter and count them.
--
-- To list a new kind of thing, define a record and an 'Item' instance.
module CV.Items
  ( -- * Modifiers
    (&)
  , HasNotes (..)
  , notes
  , HasUrl (..)
  , Dated (..)
  , Recurring (..)
    -- * Selecting
  , newest
  , fromYear
  , current
  , past
    -- * Education
  , School (..)
  , Degree (..)
  , school
  , degree
  , honors
    -- * Appointments
  , Position (..)
  , appointment
    -- * Talks
  , Talk (..)
  , talk
  , venue
  , place
    -- * Conferences and workshops
  , Event (..)
  , event
    -- * Software and other projects
  , Project (..)
  , project
  ) where

import CV.Date
import CV.Document
import CV.Rich
import Data.Function ((&))
import Data.List (sortOn)
import Data.Ord (Down (..))
import Data.Text (Text)
import Data.Text qualified as T

------------------------------------------------------------------------
-- Modifiers

-- | Things that can carry a description.
class HasNotes a where
  -- | Add a line of description: @& note "Awarded to ..."@
  note :: Rich -> a -> a

-- | Add several lines of description.
notes :: HasNotes a => [Rich] -> a -> a
notes rs a = foldl (flip note) a rs

-- | Things that can point at a web page.
class HasUrl a where
  url :: Text -> a -> a

-- | Things that happened at some time, or several times.
class Dated a where
  periods :: a -> [Period]

-- | Things that can happen more than once.
class Dated a => Recurring a where
  -- | Another occasion:
  --
  -- > appointment "Mentor" "Mathcamp" (summer 2004) & also (summer 2005)
  also :: Period -> a -> a

instance HasNotes Entry where
  note r e = e {entryNotes = entryNotes e ++ [r]}

instance Dated Entry where
  periods = entryWhen

instance Recurring Entry where
  also p e = e {entryWhen = entryWhen e ++ [p]}

------------------------------------------------------------------------
-- Selecting

-- | Most recent first, going by when each item began.
newest :: Dated a => [a] -> [a]
newest = sortOn (Down . fmap periodStart . latest)
  where
    latest a = case periods a of
      [] -> Nothing
      ps -> Just (foldr1 later ps)
    later p q = if periodStart p >= periodStart q then p else q

-- | Items that were still going on in the given year or later.
fromYear :: Dated a => Int -> [a] -> [a]
fromYear y = filter (any (touchesYear y) . periods)

-- | Items with no end date.
current :: Dated a => [a] -> [a]
current = filter (any isOngoing . periods)

-- | Items that have ended.
past :: Dated a => [a] -> [a]
past = filter (not . any isOngoing . periods)

------------------------------------------------------------------------
-- Education

data School = School
  { schoolName :: Rich
  , schoolPlace :: Rich
  , schoolYears :: Period
  , schoolDegrees :: [Degree]
  , schoolNotes :: [Rich]
  }

data Degree = Degree
  { degreeName :: Rich
  , degreeDate :: Date
  , degreeHonors :: Maybe Rich
  }

-- | > school "University of Chicago" "Chicago, Illinois" (2003 ~> 2009)
--   >   [ degree "Ph.D. in Mathematics" (june 2009) ]
school :: Rich -> Rich -> Period -> [Degree] -> School
school name where' years degrees = School name where' years degrees []

degree :: Rich -> Date -> Degree
degree name date = Degree name date Nothing

-- | > degree "A.B. in Mathematics" (june 2003) & honors "summa cum laude"
honors :: Rich -> Degree -> Degree
honors h d = d {degreeHonors = Just h}

instance HasNotes School where
  note r s = s {schoolNotes = schoolNotes s ++ [r]}

instance Dated School where
  periods s = [schoolYears s]

instance Item School where
  toEntry s =
    Entry
      { entryTitle = strong (schoolName s) <> text ", " <> schoolPlace s
      , entryWhen = [schoolYears s]
      , entryLines = map showDegree (schoolDegrees s)
      , entryNotes = schoolNotes s
      }
    where
      showDegree d =
        commas
          [ degreeName d
          , maybe mempty emph (degreeHonors d)
          , text (formatDate Long (degreeDate d))
          ]

------------------------------------------------------------------------
-- Appointments

data Position = Position
  { positionRole :: Rich
  , positionWhere :: Rich
  , positionWhen :: [Period]
  , positionNotes :: [Rich]
  }

-- | > appointment "Associate Professor" "The Ohio State University" (2020 ~> 2026)
--   >   & note "Mathematics 4345: Formal Proof"
appointment :: Rich -> Rich -> Period -> Position
appointment role where' when = Position role where' [when] []

instance HasNotes Position where
  note r p = p {positionNotes = positionNotes p ++ [r]}

instance Dated Position where
  periods = positionWhen

instance Recurring Position where
  also p a = a {positionWhen = positionWhen a ++ [p]}

instance Item Position where
  toEntry p =
    Entry
      { entryTitle = commas [strong (positionRole p), positionWhere p]
      , entryWhen = positionWhen p
      , entryLines = []
      , entryNotes = positionNotes p
      }

------------------------------------------------------------------------
-- Talks

data Talk = Talk
  { talkTitle :: Rich
  , talkWhen :: Period
  , talkVenue :: Maybe Rich  -- ^ the seminar, session or conference
  , talkPlace :: Maybe Rich  -- ^ the institution or city
  , talkUrl :: Maybe Text
  , talkNotes :: [Rich]
  }

talk :: Rich -> Period -> Talk
talk what when = Talk what when Nothing Nothing Nothing []

-- | The seminar, session or conference a talk was part of.
venue :: Rich -> Talk -> Talk
venue v t = t {talkVenue = Just v}

-- | Where it was held.
place :: Rich -> Talk -> Talk
place p t = t {talkPlace = Just p}

instance HasUrl Talk where
  url u t = t {talkUrl = Just u}

instance HasNotes Talk where
  note r t = t {talkNotes = talkNotes t ++ [r]}

instance Dated Talk where
  periods t = [talkWhen t]

instance Item Talk where
  toEntry t =
    Entry
      { entryTitle = talkTitle t
      , entryWhen = [talkWhen t]
      , entryLines =
          [ commas
              [ maybe mempty (maybe id link (talkUrl t)) (talkVenue t)
              , maybe mempty id (talkPlace t)
              ]
          ]
      , entryNotes = talkNotes t
      }

------------------------------------------------------------------------
-- Conferences and workshops

data Event = Event
  { eventName :: Rich
  , eventPlace :: Rich
  , eventWhen :: Period
  , eventUrl :: Maybe Text
  }

-- | > event "Nil Phenomena in Topology" "Vanderbilt University" (april 14 2007 ~> april 15 2007)
event :: Rich -> Rich -> Period -> Event
event name where' when = Event name where' when Nothing

instance HasUrl Event where
  url u e = e {eventUrl = Just u}

instance Dated Event where
  periods e = [eventWhen e]

instance Item Event where
  toEntry e =
    Entry
      { entryTitle = maybe id link (eventUrl e) (eventName e)
      , entryWhen = [eventWhen e]
      , entryLines = [eventPlace e]
      , entryNotes = []
      }

------------------------------------------------------------------------
-- Software and other projects

data Project = Project
  { projectName :: Rich
  , projectUrl :: Text
  , projectWhen :: Period
  , projectNotes :: [Rich]
  }

-- | > project "TikZJax" "https://github.com/kisonecat/tikzjax" (since 2019)
project :: Rich -> Text -> Period -> Project
project name home when = Project name home when []

instance HasNotes Project where
  note r p = p {projectNotes = projectNotes p ++ [r]}

instance Dated Project where
  periods p = [projectWhen p]

instance Item Project where
  toEntry p =
    Entry
      { entryTitle = strong (projectName p)
      , entryWhen = [projectWhen p]
      , entryLines = [link (projectUrl p) (code (stripScheme (projectUrl p)))]
      , entryNotes = projectNotes p
      }
    where
      stripScheme u = maybe u id (T.stripPrefix "https://" u)
