-- | Dates as a CV needs them: sometimes a year, sometimes a season or
-- a month, sometimes an exact day; and periods built from them.
--
-- Dates are written the way one says them:
--
-- > 2009                        -- a year
-- > june 2009                   -- a month
-- > summer 2010                 -- a season
-- > october 31 2026             -- a day
-- > 2003 ~> 2009                -- a span
-- > july 13 2020 ~> july 16 2020
-- > since (autumn 2023)         -- ongoing
--
-- Because they are structured rather than strings, entries can be
-- sorted, filtered ('CV.Items.fromYear', 'CV.Items.current') and
-- formatted consistently in every output.
module CV.Date
  ( -- * Dates
    Date (..)
  , Part (..)
  , Season (..)
  , IsDate (..)
  , MonthArg
    -- ** Months
  , january, february, march, april, may, june
  , july, august, september, october, november, december
    -- ** Seasons
  , winter, spring, summer, fall, autumn
    -- * Periods
  , Period (..)
  , (~>)
  , since
  , periodStart
  , periodEnd
  , isOngoing
  , touchesYear
    -- * Formatting
  , DateStyle (..)
  , formatDate
  , formatPeriod
  , monthYear
  ) where

import Data.Text (Text)
import Data.Text qualified as T

data Season = Winter | Spring | Summer | Fall | Autumn
  deriving (Eq, Show)

-- | How precisely a date is known within its year.
data Part
  = WholeYear
  | InSeason Season
  | InMonth Int      -- ^ 1–12
  | OnDay Int Int    -- ^ month, day
  deriving (Eq, Show)

data Date = Date {dateYear :: Int, datePart :: Part}
  deriving (Eq, Show)

-- | Chronological order.  A bare year sorts before anything more
-- specific within it; seasons sort by the month they begin.
instance Ord Date where
  compare a b = compare (key a) (key b)
    where
      key (Date y p) = case p of
        WholeYear -> (y, 0, 0)
        InSeason s -> (y, seasonMonth s, 0)
        InMonth m -> (y, m, 0)
        OnDay m d -> (y, m, d)
      seasonMonth = \case
        Winter -> 1 :: Int
        Spring -> 3
        Summer -> 6
        Fall -> 9
        Autumn -> 9

-- | So that a numeric literal is a year: @2009 :: Date@.
instance Num Date where
  fromInteger y = Date (fromInteger y) WholeYear
  (+) = noArithmetic
  (*) = noArithmetic
  abs = noArithmetic
  signum = noArithmetic
  negate = noArithmetic

noArithmetic :: a
noArithmetic = error "CV.Date: dates are numeric literals only; arithmetic is not supported"

-- | Things a date can stand in for: itself, or the period consisting
-- of just that date.  This is what lets @june 2009@ be used wherever
-- a 'Period' is expected.
class IsDate a where
  fromDate :: Date -> a

instance IsDate Date where
  fromDate = id

instance IsDate Period where
  fromDate = At

-- | What a month name can be applied to: a year (@june 2009@) or a
-- day and then a year (@june 5 2009@).
class MonthArg r where
  month :: Int -> Int -> r

instance MonthArg Date where
  month m y = Date y (InMonth m)

instance MonthArg Period where
  month m y = At (Date y (InMonth m))

instance (a ~ Int, IsDate d) => MonthArg (a -> d) where
  month m d y = fromDate (Date y (OnDay m d))

january, february, march, april, may, june, july, august, september, october, november, december
  :: MonthArg r => Int -> r
january = month 1
february = month 2
march = month 3
april = month 4
may = month 5
june = month 6
july = month 7
august = month 8
september = month 9
october = month 10
november = month 11
december = month 12

winter, spring, summer, fall, autumn :: IsDate d => Int -> d
winter y = fromDate (Date y (InSeason Winter))
spring y = fromDate (Date y (InSeason Spring))
summer y = fromDate (Date y (InSeason Summer))
fall y = fromDate (Date y (InSeason Fall))
autumn y = fromDate (Date y (InSeason Autumn))

------------------------------------------------------------------------
-- Periods

data Period
  = At Date            -- ^ a single date
  | Between Date Date  -- ^ from, to
  | Since Date         -- ^ from then until now
  deriving (Eq, Show)

-- | @2009 :: Period@ is the year 2009.
instance Num Period where
  fromInteger = At . fromInteger
  (+) = noArithmetic
  (*) = noArithmetic
  abs = noArithmetic
  signum = noArithmetic
  negate = noArithmetic

-- | A span: @2003 ~> 2009@.
(~>) :: Date -> Date -> Period
(~>) = Between

infix 5 ~>

-- | Ongoing: @since 2020@.
since :: Date -> Period
since = Since

periodStart :: Period -> Date
periodStart = \case
  At d -> d
  Between d _ -> d
  Since d -> d

-- | 'Nothing' means the period has not ended.
periodEnd :: Period -> Maybe Date
periodEnd = \case
  At d -> Just d
  Between _ d -> Just d
  Since _ -> Nothing

isOngoing :: Period -> Bool
isOngoing = (== Nothing) . periodEnd

-- | Does the period include any part of this year or a later one?
touchesYear :: Int -> Period -> Bool
touchesYear y p = maybe True ((>= y) . dateYear) (periodEnd p)

------------------------------------------------------------------------
-- Formatting

data DateStyle
  = Compact  -- ^ for the date column: @Oct 31, 2026@, @2020–@
  | Long     -- ^ for prose: @October 31, 2026@, @2020–present@
  deriving (Eq, Show)

monthName :: DateStyle -> Int -> Text
monthName style m = case style of
  Long -> name
  Compact -> T.take 3 name
  where
    name =
      [ "January", "February", "March", "April", "May", "June"
      , "July", "August", "September", "October", "November", "December"
      ]
        !! ((m - 1) `mod` 12)

-- | The part of a date before the year: @"Oct 31"@, @"Summer"@, @""@.
partText :: DateStyle -> Part -> Text
partText style = \case
  WholeYear -> ""
  InSeason s -> T.pack (show s)
  InMonth m -> monthName style m
  OnDay m d -> monthName style m <> " " <> tshow d

tshow :: Int -> Text
tshow = T.pack . show

formatDate :: DateStyle -> Date -> Text
formatDate style (Date y p) = case p of
  WholeYear -> tshow y
  OnDay _ _ -> partText style p <> ", " <> tshow y
  _ -> partText style p <> " " <> tshow y

-- | Periods are abbreviated the way a person would: the year is not
-- repeated within a year, nor the month within a month.
--
-- > Jul 13–16, 2020      May 30–Jun 3, 2011      Jun 2018–Jul 2019
formatPeriod :: DateStyle -> Period -> Text
formatPeriod style = \case
  At d -> formatDate style d
  Since d -> formatDate style d <> dash <> (if style == Long then "present" else "")
  Between a b
    | a == b -> formatDate style a
    | dateYear a /= dateYear b -> formatDate style a <> dash <> formatDate style b
    | otherwise -> case (datePart a, datePart b) of
        (OnDay m d, OnDay m' d')
          | m == m' -> monthName style m <> " " <> tshow d <> dash <> tshow d' <> ", " <> year
          | otherwise -> partText style (datePart a) <> dash <> formatDate style b
        (WholeYear, _) -> formatDate style a <> dash <> formatDate style b
        (_, WholeYear) -> formatDate style a <> dash <> formatDate style b
        (pa, _) -> partText style pa <> dash <> formatDate style b
      where
        year = tshow (dateYear a)
  where
    dash = "\8211"

-- | @12.2026@, the form the page footer uses.
monthYear :: Date -> Text
monthYear (Date y p) = case p of
  InMonth m -> two m <> "." <> tshow y
  OnDay m _ -> two m <> "." <> tshow y
  _ -> tshow y
  where
    two n = T.justifyRight 2 '0' (tshow n)
