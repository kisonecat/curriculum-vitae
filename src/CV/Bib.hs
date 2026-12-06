{-# LANGUAGE TemplateHaskell #-}

-- | Bibliographies: BibTeX files as data.
--
-- A 'Bibliography' is just a list of entries, so selecting what goes
-- into a CV is ordinary list processing:
--
-- > papers = $(embedBibliography "papers.bib")
-- >
-- > recent   = newestFirst (publishedSince 2020 papers)
-- > selected = withKeyword "selected" papers
-- > articles = ofType "article" papers
module CV.Bib
  ( -- * Loading
    Bibliography
  , BibEntry (..)
  , embedBibliography
  , readBibliography
  , parseBibliography
    -- * Fields
  , field
  , title
  , year
  , authors
  , editors
  , keywords
  , href
  , Name (..)
    -- * Selecting
  , newestFirst
  , ofType
  , withKeyword
  , withKeys
  , publishedSince
  , authoredBy
  ) where

import CV.Bib.Parse
import CV.Bib.TeX
import CV.Rich (Rich)
import Data.ByteString qualified as BS
import Data.Char (isDigit, isLower, isSpace)
import Data.FileEmbed (embedFile, makeRelativeToProject)
import Data.List (sortOn)
import Data.Maybe (fromMaybe, mapMaybe)
import Data.Ord (Down (..))
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.Encoding qualified as T
import Language.Haskell.TH (Exp, Q)

type Bibliography = [BibEntry]

------------------------------------------------------------------------
-- Loading

-- | Parse, or stop with a message that says where the file is wrong.
parseBibliography :: FilePath -> Text -> Bibliography
parseBibliography path = either (error . ("\n" ++)) id . parseBibTeX path

readBibliography :: FilePath -> IO Bibliography
readBibliography path = parseBibliography path . T.decodeUtf8 <$> BS.readFile path

-- | Embed a @.bib@ file (named relative to the @.cabal@ file) in the
-- program, as a pure 'Bibliography'.  The file is tracked as a
-- dependency, so editing it triggers a rebuild.
embedBibliography :: FilePath -> Q Exp
embedBibliography path =
  [|parseBibliography path (T.decodeUtf8 $(makeRelativeToProject path >>= embedFile))|]

------------------------------------------------------------------------
-- Fields

title :: BibEntry -> Rich
title = maybe mempty detex . field "title"

-- | The first four-digit number in the @year@ (or @date@) field.
year :: BibEntry -> Maybe Int
year e = firstYear =<< (field "year" e `orElse` field "date" e)
  where
    orElse a b = maybe b Just a
    firstYear t =
      let digits = T.takeWhile isDigit (T.dropWhile (not . isDigit) t)
       in if T.length digits == 4 then Just (read (T.unpack digits)) else Nothing

keywords :: BibEntry -> [Text]
keywords = maybe [] (filter (not . T.null) . map T.strip . T.split (`elem` (",;" :: String))) . field "keywords"

-- | Where a reader should be sent: the DOI if there is one, then an
-- arXiv identifier, then the URL.
href :: BibEntry -> Maybe Text
href e =
  firstJust
    [ ("https://doi.org/" <>) . stripDoi <$> field "doi" e
    , arxiv
    , T.filter (not . isSpace) <$> field "url" e
    ]
  where
    firstJust = foldr (\a b -> maybe b Just a) Nothing
    stripDoi d = fromMaybe d (T.stripPrefix "https://doi.org/" (T.strip d))
    arxiv = case (T.toLower <$> field "archiveprefix" e, field "eprint" e) of
      (Just "arxiv", Just ident) -> Just ("https://arxiv.org/abs/" <> T.strip ident)
      _ -> Nothing

-- | A person's name.  The family name includes any particle (\"von\");
-- a suffix such as \"Jr.\" is kept apart.
data Name = Name
  { given :: Text
  , family :: Text
  , suffix :: Text
  }
  deriving (Eq, Show)

authors, editors :: BibEntry -> [Name]
authors = maybe [] parseNames . field "author"
editors = maybe [] parseNames . field "editor"

-- | Split a BibTeX name list on @and@ and read each name in either
-- the @Family, Given@ or the @Given Family@ form.
parseNames :: Text -> [Name]
parseNames = mapMaybe parseName . splitTop isAnd . T.words
  where
    isAnd w = T.toLower w == "and"

parseName :: [Text] -> Maybe Name
parseName ws
  | null cleaned = Nothing
  | otherwise = Just $ case commaParts ws of
      [fam, giv] -> Name (join giv) (join fam) ""
      [fam, suf, giv] -> Name (join giv) (join fam) (join suf)
      _ -> givenFirst cleaned
  where
    cleaned = filter (not . T.null) (map detexPlain ws)
    join = T.unwords . filter (not . T.null) . map detexPlain

    -- "Ludwig van Beethoven Jr.", read from the right.
    givenFirst names =
      let (names', suf) = case reverse names of
            (s : rest@(_ : _)) | isSuffix s -> (reverse rest, s)
            _ -> (names, "")
          (giv, particles) = break isParticle (init names')
       in Name (T.unwords giv) (T.unwords (particles ++ [last names'])) suf

    isParticle w = maybe False (isLower . fst) (T.uncons w)
    isSuffix w = T.toLower (T.dropWhileEnd (== '.') w) `elem` ["jr", "sr", "ii", "iii", "iv"]

-- | Split a name's words into the parts that commas separate.
commaParts :: [Text] -> [[Text]]
commaParts = foldr step [[]]
  where
    step w parts = case (T.stripSuffix "," w, parts) of
      (Just w', _) -> [w'] : parts
      (Nothing, cur : rest) -> (w : cur) : rest
      (Nothing, []) -> [[w]]

-- | Split a list of words at the separators, ignoring separators
-- inside braces (so that @{Barnes and Noble}@ stays one name).
splitTop :: (Text -> Bool) -> [Text] -> [[Text]]
splitTop isSep = finish . foldl step ([], [], 0 :: Int)
  where
    step (done, cur, depth) w
      | depth == 0 && isSep w = (reverse cur : done, [], 0)
      | otherwise = (done, w : cur, depth + T.count "{" w - T.count "}" w)
    finish (done, cur, _) = reverse (reverse cur : done)

------------------------------------------------------------------------
-- Selecting

-- | Most recent first; entries from the same year keep their order in
-- the file, and undated entries go last.
newestFirst :: Bibliography -> Bibliography
newestFirst = sortOn (Down . year)

-- | @ofType "article"@
ofType :: Text -> Bibliography -> Bibliography
ofType t = filter ((== T.toLower t) . entryType)

-- | Entries whose @keywords@ field lists this keyword.
withKeyword :: Text -> Bibliography -> Bibliography
withKeyword k = filter (elem (T.toLower k) . map T.toLower . keywords)

-- | Exactly these entries, in the order asked for.  A key that is not
-- in the bibliography is an error, so that a typo cannot silently
-- drop a paper.
withKeys :: [Text] -> Bibliography -> Bibliography
withKeys ks bib = map find ks
  where
    find k = case filter ((== k) . entryKey) bib of
      (e : _) -> e
      [] -> error ("CV.Bib.withKeys: no entry with key " ++ show k)

publishedSince :: Int -> Bibliography -> Bibliography
publishedSince y = filter (maybe False (>= y) . year)

-- | Entries with an author of this family name.
authoredBy :: Text -> Bibliography -> Bibliography
authoredBy fam = filter (any ((== fam) . family) . authors)
