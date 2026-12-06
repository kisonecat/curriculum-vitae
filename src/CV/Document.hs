-- | The shape of a CV, and the notation for writing one down.
--
-- A 'CV' is a person and a list of sections; a section is a label and
-- a list of blocks.  Both renderers work from this one structure.
--
-- > vita :: CV
-- > vita = cv me $ do
-- >   section "Education" $ items education
-- >   section "Publications" $ do
-- >     stat (length papers) "articles"
-- >     publications (newestFirst papers)
-- >   section "Talks" $ items (newestFirst talks)
--
-- The content (@education@, @papers@, @talks@) is ordinary Haskell
-- data, kept apart from this layout, so several documents (a full CV,
-- a two-page version, a list of talks) can be cut from the same
-- material.
module CV.Document
  ( -- * The document
    CV (..)
  , Person (..)
  , person
  , Section (..)
  , Aside (..)
  , Block (..)
  , Entry (..)
    -- * Writing a CV
  , cv
  , Sections
  , section
  , Body
    -- ** What goes in a section
  , item
  , items
  , publications
  , remark
  , pageBreak
    -- ** What goes under a section's label
  , stat
  , caption
    -- * Entries
  , Item (..)
  , entry
  , brief
  ) where

import CV.Bib (BibEntry)
import CV.Date
import CV.Rich
import Control.Monad.Trans.Writer.Strict (Writer, execWriter, tell)
import Data.Text (Text)
import Data.Text qualified as T

------------------------------------------------------------------------
-- The document

data CV = CV
  { cvPerson :: Person
  , cvAsOf :: Maybe Date
    -- ^ shown in the footer; filled in with today's date when absent
  , cvSections :: [Section]
  }
  deriving (Show)

-- | Whose CV it is: what the header shows.
data Person = Person
  { firstName :: Text
  , lastName :: Text
  , position :: Rich     -- ^ e.g. \"Professor of Mathematics\"
  , affiliation :: Rich  -- ^ e.g. \"The Ohio State University\"
  , contact :: [Rich]    -- ^ address, email, web: one line each
  }
  deriving (Show)

-- | A person with only a name; fill in the rest with record syntax.
person :: Text -> Text -> Person
person first last' = Person first last' mempty mempty []

data Section = Section
  { sectionTitle :: Text
  , sectionAside :: [Aside]
  , sectionBody :: [Block]
  }
  deriving (Show)

-- | Small print under a section's label, in the margin.
data Aside
  = Stat Text Text   -- ^ a big figure and what it counts
  | Caption Rich
  deriving (Show)

data Block
  = EntryBlock Entry
  | Reference BibEntry  -- ^ a publication, formatted by the renderer
  | Remark Rich         -- ^ a muted note
  | PageBreak
  deriving (Show)

-- | The universal CV line: something that happened, and when.
--
-- Every more specific kind of item ('CV.Items.Talk',
-- 'CV.Items.Position', ...) is shown by turning it into one of these.
data Entry = Entry
  { entryTitle :: Rich      -- ^ the headline
  , entryWhen :: [Period]   -- ^ shown in the date column, one per line
  , entryLines :: [Rich]    -- ^ secondary lines: where, with whom
  , entryNotes :: [Rich]    -- ^ description, in smaller type
  }
  deriving (Show)

------------------------------------------------------------------------
-- Writing a CV

type Sections = Writer [Section] ()

type Body = Writer [Piece] ()

data Piece = InMargin Aside | InBody Block

-- | Assemble a CV.
cv :: Person -> Sections -> CV
cv who sections = CV who Nothing (execWriter sections)

-- | A section.  One with nothing in it is left out, so a filter that
-- happens to match nothing does not leave an empty heading behind.
section :: Text -> Body -> Sections
section label body
  | null blocks = pure ()
  | otherwise = tell [Section label [a | InMargin a <- parts] blocks]
  where
    parts = execWriter body
    blocks = [b | InBody b <- parts]

block :: Block -> Body
block b = tell [InBody b]

-- | One entry.
item :: Item a => a -> Body
item = block . EntryBlock . toEntry

-- | A list of entries, in the order given.
items :: Item a => [a] -> Body
items = mapM_ item

-- | A list of publications, in the order given.
publications :: [BibEntry] -> Body
publications = mapM_ (block . Reference)

-- | A muted note among the entries.
remark :: Rich -> Body
remark = block . Remark

-- | Start a new page in the PDF.
pageBreak :: Body
pageBreak = block PageBreak

-- | A figure under the section label: @stat (length papers) "articles"@.
stat :: Show n => n -> Text -> Body
stat n what = tell [InMargin (Stat (T.pack (show n)) what)]

-- | A line of small print under the section label.
caption :: Rich -> Body
caption r = tell [InMargin (Caption r)]

------------------------------------------------------------------------
-- Entries

-- | Things that can be listed in a CV.
class Item a where
  toEntry :: a -> Entry

instance Item Entry where
  toEntry = id

-- | A plain entry: @entry "NSF Graduate Research Fellowship" (2003 ~> 2008)@
entry :: Rich -> Period -> Entry
entry what when = Entry what [when] [] []

-- | Any item reduced to its headline and date, for short versions.
brief :: Item a => a -> Entry
brief a = (toEntry a) {entryNotes = []}
