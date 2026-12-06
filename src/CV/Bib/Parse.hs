-- | A BibTeX parser.
--
-- This reads the files that MathSciNet, publishers and Google Scholar
-- actually hand out: either delimiter, any capitalisation, @\@string@
-- abbreviations, @#@ concatenation, month macros, trailing commas,
-- and stray text between entries.
module CV.Bib.Parse
  ( BibEntry (..)
  , parseBibTeX
  , field
  ) where

import Control.Monad (void)
import Data.Char (isAlphaNum, isDigit, isSpace)
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Maybe (catMaybes)
import Data.Text (Text)
import Data.Text qualified as T
import Data.Void (Void)
import Text.Megaparsec
import Text.Megaparsec.Char

-- | One entry, with its fields still in raw TeX.  Field names and the
-- entry type are lower-cased; the key is kept as written.
data BibEntry = BibEntry
  { entryType :: Text
  , entryKey :: Text
  , entryFields :: Map Text Text
  }
  deriving (Eq, Show)

-- | A raw field, with surrounding space and runs of whitespace tidied.
field :: Text -> BibEntry -> Maybe Text
field name e = case Map.lookup (T.toLower name) (entryFields e) of
  Just v | not (T.null v) -> Just v
  _ -> Nothing

type Parser = Parsec Void Text

-- | Parse a whole @.bib@ file.  The 'FilePath' is only for messages.
parseBibTeX :: FilePath -> Text -> Either String [BibEntry]
parseBibTeX path input =
  case parse (items Map.empty <* eof) path input of
    Left err -> Left (errorBundlePretty err)
    Right es -> Right es

-- | Month macros every BibTeX style defines.
months :: Map Text Text
months =
  Map.fromList
    (zip
      ["jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"]
      [ "January", "February", "March", "April", "May", "June"
      , "July", "August", "September", "October", "November", "December"
      ])

-- | Entries, threading the @\@string@ definitions seen so far.
items :: Map Text Text -> Parser [BibEntry]
items macros = do
  junk
  atEnd <- option False (True <$ eof)
  if atEnd
    then pure []
    else do
      void (char '@')
      kind <- T.toLower <$> (sc *> identifier <* sc)
      case kind of
        "comment" -> skipBody >> items macros
        "preamble" -> skipBody >> items macros
        "string" -> do
          (name, value) <- delimited (assignment macros)
          items (Map.insert (T.toLower name) value macros)
        _ -> do
          e <- delimited (entryBody kind macros)
          (e :) <$> items macros

-- | Anything outside an entry is a comment.
junk :: Parser ()
junk = void (takeWhileP Nothing (/= '@'))

sc :: Parser ()
sc = void (takeWhileP Nothing isSpace)

lexeme :: Parser a -> Parser a
lexeme p = p <* sc

symbol :: Char -> Parser ()
symbol = void . lexeme . char

identifier :: Parser Text
identifier = takeWhile1P (Just "name") (\c -> isAlphaNum c || c `elem` ("_-+:./" :: String))

-- | @{ ... }@ or @( ... )@.
delimited :: Parser a -> Parser a
delimited p =
  (symbol '{' *> p <* char '}')
    <|> (symbol '(' *> p <* char ')')

-- | Skip the balanced body of a @\@comment@ or @\@preamble@.
skipBody :: Parser ()
skipBody = void (char '{' *> balanced <* char '}') <|> void (char '(' *> takeWhileP Nothing (/= ')') <* char ')')

entryBody :: Text -> Map Text Text -> Parser BibEntry
entryBody kind macros = do
  key <- lexeme (takeWhileP (Just "citation key") (\c -> not (isSpace c) && c /= ',' && c /= '}'))
  fields <- many (try (symbol ',' *> assignment macros))
  optional (symbol ',') *> sc
  pure (BibEntry kind key (Map.fromList [(T.toLower k, v) | (k, v) <- fields]))

-- | @name = value # value ...@
assignment :: Map Text Text -> Parser (Text, Text)
assignment macros = do
  name <- lexeme identifier
  symbol '='
  parts <- lexeme (piece macros) `sepBy1` symbol '#'
  pure (name, tidy (T.concat parts))

piece :: Map Text Text -> Parser Text
piece macros =
  (char '{' *> balanced <* char '}')
    <|> (char '"' *> quoted <* char '"')
    <|> takeWhile1P (Just "number") isDigit
    <|> (expand <$> identifier)
  where
    expand name =
      let k = T.toLower name
       in Map.findWithDefault (Map.findWithDefault name k months) k macros

-- | Text with balanced braces, up to (not including) the closing one.
balanced :: Parser Text
balanced = T.concat <$> many chunk
  where
    chunk =
      takeWhile1P Nothing (\c -> c /= '{' && c /= '}' && c /= '\\')
        <|> escaped
        <|> (wrap <$> (char '{' *> balanced <* char '}'))
    wrap t = "{" <> t <> "}"

-- | Text inside double quotes; braces protect a quote character.
quoted :: Parser Text
quoted = T.concat <$> many chunk
  where
    chunk =
      takeWhile1P Nothing (\c -> c /= '{' && c /= '}' && c /= '"' && c /= '\\')
        <|> escaped
        <|> (wrap <$> (char '{' *> balanced <* char '}'))
    wrap t = "{" <> t <> "}"

-- | A backslash and the character after it, kept as they are.
escaped :: Parser Text
escaped = do
  void (char '\\')
  c <- optional anySingle
  pure (T.pack ('\\' : catMaybes [c]))

-- | Collapse whitespace (fields are often wrapped across lines).
tidy :: Text -> Text
tidy = T.unwords . T.words
