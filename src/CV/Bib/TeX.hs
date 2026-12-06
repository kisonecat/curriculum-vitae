-- | Turning the TeX found in BibTeX fields into 'Rich' text.
--
-- This is not a TeX interpreter.  It understands what bibliographic
-- data really contains: protective braces, accents, a few symbols and
-- font commands, and inline mathematics (which is passed through for
-- the renderers to typeset).
module CV.Bib.TeX
  ( detex
  , detexPlain
  ) where

import CV.Rich
import Data.Char (isAlpha, isSpace)
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Text (Text)
import Data.Text qualified as T

-- | Decode a field to rich text.
detex :: Text -> Rich
detex = squeeze . fst . run . T.unpack
  where
    -- Leading and trailing space would otherwise survive brace removal.
    squeeze (Rich xs) = Rich (trimEnds xs)
    trimEnds = onLast T.stripEnd . onFirst T.stripStart
    onFirst f (Str t : r) = Str (f t) : r
    onFirst _ xs = xs
    onLast f xs = reverse (onFirst f (reverse xs))

-- | Decode a field to plain text (names, pages, volumes).
detexPlain :: Text -> Text
detexPlain = T.strip . plain . detex

-- | Parse until the end of input or an unmatched closing brace,
-- returning what is left after it.
run :: String -> (Rich, String)
run = go mempty
  where
    go acc [] = (acc, [])
    go acc ('}' : r) = (acc, r)
    go acc ('{' : r) =
      let (inner, r') = run r in go (acc <> inner) r'
    go acc ('$' : r) =
      let (m, r') = break (== '$') r
       in go (acc <> math (fixMath (T.pack m))) (drop 1 r')
    go acc ('\\' : r) = command acc r
    go acc ('-' : '-' : '-' : r) = go (acc <> text "\8212") r
    go acc ('-' : '-' : r) = go (acc <> text "\8211") r
    go acc ('`' : '`' : r) = go (acc <> text "\8220") r
    go acc ('\'' : '\'' : r) = go (acc <> text "\8221") r
    go acc ('`' : r) = go (acc <> text "\8216") r
    go acc ('\'' : r) = go (acc <> text "\8217") r
    go acc ('~' : r) = go (acc <> text "\160") r
    go acc (c : r)
      | isSpace c = go (acc <> text " ") (dropWhile isSpace r)
      | otherwise = go (acc <> text (T.singleton c)) r

    -- We are just past a backslash.
    command acc r = case r of
      [] -> (acc, [])
      (c : rest)
        | Just mark <- Map.lookup c symbolAccents ->
            let (base, rest') = argument rest
             in go (acc <> text (accented mark base)) rest'
        | not (isAlpha c) -> go (acc <> text (T.singleton c)) rest
      _ ->
        let (name, rest) = span isAlpha r
            afterSpace = dropWhile isSpace rest
         in case name of
              _ | Just t <- Map.lookup name symbols -> go (acc <> text t) (gobble rest)
              [c] | Just mark <- Map.lookup c letterAccents ->
                let (base, rest') = argument afterSpace
                 in go (acc <> text (accented mark base)) rest'
              _ | name `elem` ["emph", "textit", "textsl", "it", "em"] ->
                    let (inner, rest') = group afterSpace in go (acc <> emph inner) rest'
                | name `elem` ["textbf", "bf"] ->
                    let (inner, rest') = group afterSpace in go (acc <> strong inner) rest'
                | name `elem` ["texttt", "url"] ->
                    let (inner, rest') = group afterSpace in go (acc <> code (plain inner)) rest'
                -- Anything else: drop the command, keep what follows.
                | otherwise -> go acc afterSpace

    -- A control word swallows the spaces after it, and an empty group
    -- (as in @\TeX{}@) used to end it.
    gobble r = case dropWhile isSpace r of
      '{' : '}' : r' -> r'
      r' -> r'

    -- The braced group that a font command applies to.
    group ('{' : r) = run r
    group r = (mempty, r)

    -- The letter an accent applies to: @e@, @{e}@, @\i@ or @{\i}@.
    argument :: String -> (String, String)
    argument r = case dropWhile isSpace r of
      '{' : r' ->
        let (inner, r'') = break (== '}') r'
         in (dotless inner, drop 1 r'')
      '\\' : r' ->
        let (name, r'') = span isAlpha r' in (dotless ('\\' : name), dropWhile isSpace r'')
      c : r' -> ([c], r')
      [] -> ([], [])

    dotless s = case s of
      "\\i" -> "i"
      "\\j" -> "j"
      _ -> s

-- | Old AMS-TeX spellings that modern LaTeX and MathML tools reject.
fixMath :: Text -> Text
fixMath =
  T.replace "\\Bbb " "\\mathbb "
    . T.replace "\\Bbb{" "\\mathbb{"
    . T.replace "\\bf " "\\mathbf "
    . T.replace "\\cal " "\\mathcal "

-- | Accent commands spelled with a symbol, and their combining marks.
symbolAccents :: Map Char Char
symbolAccents =
  Map.fromList
    [ ('\'', '\x301'), ('`', '\x300'), ('^', '\x302'), ('"', '\x308')
    , ('~', '\x303'), ('=', '\x304'), ('.', '\x307')
    ]

-- | Accent commands spelled with a letter.
letterAccents :: Map Char Char
letterAccents =
  Map.fromList
    [ ('c', '\x327'), ('H', '\x30B'), ('u', '\x306'), ('v', '\x30C')
    , ('k', '\x328'), ('r', '\x30A'), ('d', '\x323'), ('b', '\x331')
    ]

-- | Apply a combining mark to the first letter, using the precomposed
-- character when Unicode has one.
accented :: Char -> String -> Text
accented mark base = case base of
  [] -> ""
  (c : rest) -> T.pack (maybe [c, mark] pure (Map.lookup (mark, c) precomposed) ++ rest)

precomposed :: Map (Char, Char) Char
precomposed =
  Map.fromList $
    concat
      [ pairs '\x301' "aeiouyAEIOUYcnszCNSZlLrR" "áéíóúýÁÉÍÓÚÝćńśźĆŃŚŹĺĹŕŔ"
      , pairs '\x300' "aeiouAEIOU" "àèìòùÀÈÌÒÙ"
      , pairs '\x302' "aeiouAEIOUcgshwyCGSHWY" "âêîôûÂÊÎÔÛĉĝŝĥŵŷĈĜŜĤŴŶ"
      , pairs '\x308' "aeiouyAEIOUY" "äëïöüÿÄËÏÖÜŸ"
      , pairs '\x303' "anoANOiuIU" "ãñõÃÑÕĩũĨŨ"
      , pairs '\x304' "aeiouAEIOU" "āēīōūĀĒĪŌŪ"
      , pairs '\x307' "zZcCgGeEI" "żŻċĊġĠėĖİ"
      , pairs '\x327' "cCsStTgkKlLnNrR" "çÇşŞţŢģķĶļĻņŅŗŖ"
      , pairs '\x30B' "oOuU" "őŐűŰ"
      , pairs '\x306' "aAgGuUeEiIoO" "ăĂğĞŭŬĕĔĭĬŏŎ"
      , pairs '\x30C' "cCsSzZeErRnNdDtT" "čČšŠžŽěĚřŘňŇďĎťŤ"
      , pairs '\x328' "aAeEiIuU" "ąĄęĘįĮųŲ"
      , pairs '\x30A' "aAuU" "åÅůŮ"
      ]
  where
    pairs mark bases composed = zip (map (mark,) bases) composed

-- | Control words that stand for a piece of text.
symbols :: Map String Text
symbols =
  Map.fromList
    [ ("TeX", "TeX"), ("LaTeX", "LaTeX"), ("BibTeX", "BibTeX")
    , ("i", "ı"), ("j", "ȷ"), ("o", "ø"), ("O", "Ø"), ("l", "ł"), ("L", "Ł")
    , ("ss", "ß"), ("ae", "æ"), ("AE", "Æ"), ("oe", "œ"), ("OE", "Œ")
    , ("aa", "å"), ("AA", "Å")
    , ("textendash", "\8211"), ("textemdash", "\8212"), ("ldots", "\8230"), ("dots", "\8230")
    , ("textquoteright", "\8217"), ("textquoteleft", "\8216")
    , ("S", "§"), ("P", "¶"), ("copyright", "©")
    ]
