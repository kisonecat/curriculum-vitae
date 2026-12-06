{-# LANGUAGE DeriveLift #-}
{-# LANGUAGE TemplateHaskellQuotes #-}

-- | Rich text: the prose that appears in a CV.
--
-- A 'Rich' value is format-neutral.  It knows about emphasis, links
-- and mathematics, but nothing about LaTeX or HTML; the renderers
-- decide how each of those looks.
--
-- With @OverloadedStrings@ a string literal /is/ a 'Rich', written in
-- a small markup language (see 'markup'):
--
-- > "Free group actions on $S^n$, *summa cum laude*, [a link](https://example.com)"
--
-- Because TeX is full of backslashes, there is also a quasiquoter that
-- takes its contents verbatim:
--
-- > [rich|Linear actions of $\mathbb{Z}/p \times \mathbb{Z}/p$ on $S^n \times S^n$|]
module CV.Rich
  ( Rich (..)
  , Inline (..)
    -- * Writing rich text
  , markup
  , rich
  , text
  , shown
  , emph
  , strong
  , code
  , math
  , link
  , br
    -- * Combining
  , (<+>)
  , commas
  , sepBy
    -- * Inspecting
  , isEmpty
  , plain
  , endsWithAny
  ) where

import Data.Char (isSpace)
import Data.List (intersperse, isPrefixOf)
import Data.String (IsString (..))
import Data.Text (Text)
import Data.Text qualified as T
import Language.Haskell.TH.Quote (QuasiQuoter (..))
import Language.Haskell.TH.Syntax (Lift)

-- | A run of inline content.
newtype Rich = Rich [Inline]
  deriving (Eq, Show, Lift)

data Inline
  = Str Text        -- ^ literal Unicode text
  | Emph Rich
  | Strong Rich
  | Code Text
  | Math Text       -- ^ TeX math, without the dollar signs
  | Link Text Rich  -- ^ URL, then what to show
  | Break           -- ^ a forced line break
  deriving (Eq, Show, Lift)

instance Semigroup Rich where
  Rich a <> Rich b = Rich (fuse (a ++ b))

instance Monoid Rich where
  mempty = Rich []

instance IsString Rich where
  fromString = markup . T.pack

-- | Merge neighbouring 'Str's so that equality and rendering are tidy.
fuse :: [Inline] -> [Inline]
fuse (Str a : Str b : rest) = fuse (Str (a <> b) : rest)
fuse (x : rest) = x : fuse rest
fuse [] = []

------------------------------------------------------------------------
-- Combinators

-- | Literal text: no markup is interpreted.
text :: Text -> Rich
text t
  | T.null t = mempty
  | otherwise = Rich [Str t]

-- | A number (or anything else with a 'Show' instance) as text.
shown :: Show a => a -> Rich
shown = text . T.pack . show

emph, strong :: Rich -> Rich
emph r = Rich [Emph r]
strong r = Rich [Strong r]

code, math :: Text -> Rich
code t = Rich [Code t]
math t = Rich [Math t]

-- | @link url shown@.  An empty URL gives back the text unlinked.
link :: Text -> Rich -> Rich
link url shown
  | T.null (T.strip url) = shown
  | otherwise = Rich [Link (T.strip url) shown]

br :: Rich
br = Rich [Break]

-- | Join with a space, unless either side is empty.
(<+>) :: Rich -> Rich -> Rich
a <+> b
  | isEmpty a = b
  | isEmpty b = a
  | otherwise = a <> text " " <> b

infixr 6 <+>

-- | Join the non-empty pieces with a separator.
sepBy :: Rich -> [Rich] -> Rich
sepBy s = mconcat . intersperse s . filter (not . isEmpty)

commas :: [Rich] -> Rich
commas = sepBy (text ", ")

isEmpty :: Rich -> Bool
isEmpty (Rich xs) = null xs

-- | Forget all structure.  Useful for PDF metadata, HTML attributes
-- and for deciding about punctuation.
plain :: Rich -> Text
plain (Rich xs) = T.concat (map go xs)
  where
    go = \case
      Str t -> t
      Emph r -> plain r
      Strong r -> plain r
      Code t -> t
      Math t -> t
      Link _ r -> plain r
      Break -> " "

-- | Does the visible text end with one of these characters?
endsWithAny :: [Char] -> Rich -> Bool
endsWithAny cs r = case T.unsnoc (T.stripEnd (plain r)) of
  Just (_, c) -> c `elem` cs
  Nothing -> False

------------------------------------------------------------------------
-- Markup

-- | Parse the little markup language used for string literals.
--
-- [@$...$@]            TeX mathematics
-- [@*...*@]            emphasis
-- [@**...**@]          strong
-- [@\`...\`@]          code
-- [@\[shown\](url)@]   a link
-- [@--@, @---@]        en dash, em dash
-- [@~@]                a non-breaking space
-- [@'@]                a typographic apostrophe
-- [@\\x@]              the character @x@, literally (so @\\$@ is a dollar sign)
--
-- The parser is total: anything that does not form valid markup (an
-- unclosed @*@, say) is simply kept as text.
markup :: Text -> Rich
markup = Rich . fuse . go . T.unpack
  where
    go :: String -> [Inline]
    go [] = []
    go ('\\' : c : r) = str [c] : go r
    go ('$' : r)
      | Just (m, r') <- upTo "$" r = Math (T.pack m) : go r'
    go ('`' : r)
      | Just (m, r') <- upTo "`" r = Code (T.pack m) : go r'
    go ('*' : '*' : r)
      | Just (m, r') <- upTo "**" r, tight m = Strong (inner m) : go r'
    go ('*' : r)
      | Just (m, r') <- upTo "*" r, tight m = Emph (inner m) : go r'
    go ('[' : r)
      | Just (shown, '(' : r1) <- bracketed r
      , Just (url, r2) <- upTo ")" r1 =
          Link (T.pack url) (inner shown) : go r2
    go ('-' : '-' : '-' : r) = str "\8212" : go r
    go ('-' : '-' : r) = str "\8211" : go r
    go ('~' : r) = str "\160" : go r
    go ('\'' : r) = str "\8217" : go r
    go (c : r) = str [c] : go r

    str = Str . T.pack
    inner = Rich . fuse . go

    -- Delimited content must not begin or end with a space, so that
    -- "2 * 3 * 4" is not mistaken for emphasis.
    tight m = not (any isSpace (take 1 m)) && not (isSpace (last m))

    -- Everything up to the delimiter (which must be non-empty), and
    -- what follows it.
    upTo :: String -> String -> Maybe (String, String)
    upTo delim = scan []
      where
        scan _ [] = Nothing
        scan acc s@(c : cs)
          | delim `isPrefixOf` s =
              if null acc then Nothing else Just (reverse acc, drop (length delim) s)
          | otherwise = scan (c : acc) cs

    -- The text of a link, allowing nested brackets.
    bracketed :: String -> Maybe (String, String)
    bracketed = scan (0 :: Int) []
      where
        scan _ _ [] = Nothing
        scan 0 acc (']' : cs) = Just (reverse acc, cs)
        scan n acc (']' : cs) = scan (n - 1) (']' : acc) cs
        scan n acc ('[' : cs) = scan (n + 1) ('[' : acc) cs
        scan n acc (c : cs) = scan n (c : acc) cs

-- | A quasiquoter for 'markup' whose contents are taken verbatim, so
-- that TeX's backslashes need no escaping.
rich :: QuasiQuoter
rich =
  QuasiQuoter
    { quoteExp = \s -> [|markup (T.pack s)|]
    , quotePat = unsupported
    , quoteType = unsupported
    , quoteDec = unsupported
    }
  where
    unsupported _ = fail "[rich|...|] can only be used as an expression"
