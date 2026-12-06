{-# LANGUAGE OverloadedStrings #-}

module CurriculumVitae
  ( (+=+)
  , Date(..)
  , Degree(..)
  , degree
  , withHonor
  , Education(..)
  , education
  , Vita(..)
  , Presentation(..)
  , aPresentation
  , URL(..)
  , Timestamped(..)
  ) where

import qualified Data.Text           as T
import qualified Data.Time.Calendar as Calendar
import Data.Range

data Date = January Integer
          | February Integer
          | March Integer
          | April Integer
          | May Integer
          | June Integer
          | July Integer
          | August Integer
          | September Integer
          | October Integer
          | November Integer
          | December Integer
          | Year Integer
          | Day Calendar.Day
          deriving (Show)

data Degree = Degree
              { degreeName :: T.Text
              , honor :: Maybe T.Text
              , degreeDate :: Range Date
              } deriving (Show)

degree x = Degree { degreeName = x, honor = Nothing, degreeDate = InfiniteRange }
withHonor :: Degree -> T.Text -> Degree
withHonor d x = d { honor = Just x }

-- | Educational history
data Education = Education
               { institution :: T.Text   -- ^ e.g. Massachusetts Institute of Technology
               , city :: T.Text  -- ^ e.g. Cambridge, Massachusetts
               , educationDate :: Range Date
               , degrees :: [Degree] -- ^ List earned degrees
               } deriving (Show)

education x = Education { institution = x, city = "", educationDate = InfiniteRange, degrees = [] }

newtype URL = URL T.Text deriving (Show)

data Presentation = Presentation
               { title :: T.Text
               , conference :: Maybe T.Text
               , seminar :: Maybe T.Text
               , website :: Maybe URL
               , location :: Maybe T.Text
               , presentationDate :: Range Date
               } deriving (Show)

aPresentation = Presentation { title = ""
                             , conference = Nothing
                             , seminar = Nothing
                             , website = Nothing
                             , location = Nothing
                             , presentationDate = InfiniteRange
                             }

class Timestamped a where
  at :: a -> Date -> a
  during :: a -> Range Date -> a
  timestamp :: a -> Range Date

instance Timestamped Presentation where
  at p d = p { presentationDate = SingletonRange d }
  during p d = p { presentationDate = d }
  timestamp p = presentationDate p

instance Timestamped Education where
  at p d = p { educationDate = SingletonRange d }
  during p d = p { educationDate = d }
  timestamp p = educationDate p

instance Timestamped Degree where
  at p d = p { degreeDate = SingletonRange d }
  during p d = p { degreeDate = d }
  timestamp p = degreeDate p
  
data Vita = Vita
            { educations    :: [Education]
            , presentations :: [Presentation]
            --   basics       :: Maybe Basics
            -- , work         :: [Work]
            -- , volunteer    :: [Volunteer]

            -- , awards       :: [Award]
            -- , publications :: [Publication]
            -- , skills       :: [Skill]
            -- , languages    :: [Language]
            -- , interests    :: [Interest]
            -- , references   :: [Reference]
            } deriving (Show)
