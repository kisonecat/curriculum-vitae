-- | Rendering a 'CV' as a LaTeX document for @swisscv.cls@.
--
-- The output is meant to be read as well as compiled: one command per
-- entry, in the vocabulary the class defines.
module CV.Render.LaTeX
  ( renderLaTeX
  , richTeX
  , escapeTeX
  ) where

import CV.Bib qualified as Bib
import CV.Bib.Format (formatReference)
import CV.Date
import CV.Document
import CV.Rich
import Data.Text (Text)
import Data.Text qualified as T

renderLaTeX :: CV -> Text
renderLaTeX doc =
  T.unlines $
    [ "% Generated from the Haskell sources by `cv`. Edit those, not this."
    , "\\documentclass[nobib]{swisscv}"
    , "\\usepackage{amssymb}"
    , ""
    , "\\name{" <> escapeTeX (firstName who) <> "}{" <> escapeTeX (lastName who) <> "}"
    , "\\position{" <> richTeX (position who) <> "}"
    , "\\affiliation{" <> richTeX (affiliation who) <> "}"
    , "\\contact{%\n  " <> T.intercalate "\\\\\n  " (map richTeX (contact who)) <> "}"
    , "\\cvfooter{" <> escapeTeX (lastName who) <> " / CV}{" <> maybe "" monthYear (cvAsOf doc) <> "}"
    , "\\AtBeginDocument{\\hypersetup{pdftitle={" <> escapeTeX fullName <> " -- Curriculum Vitae},pdfauthor={" <> escapeTeX fullName <> "}}}"
    , ""
    , "\\begin{document}"
    , "\\makecvheader"
    ]
      ++ concatMap (sectionTeX isMe) (cvSections doc)
      ++ ["", "\\end{document}"]
  where
    who = cvPerson doc
    fullName = firstName who <> " " <> lastName who
    isMe n = Bib.family n == lastName who

sectionTeX :: (Bib.Name -> Bool) -> Section -> [Text]
sectionTeX isMe s =
  [ ""
  , "\\setlength\\cvdatewidth{" <> dateWidth <> "}"
  , "\\cvsection{" <> escapeTeX (sectionTitle s) <> "}" <> aside
  ]
    ++ map blockTeX (sectionBody s)
  where
    aside = case sectionAside s of
      [] -> ""
      as -> "[%\n" <> T.concat ["  " <> asideTeX a <> "%\n" | a <- as] <> "]"

    asideTeX = \case
      Stat n what -> "\\cvstat{" <> escapeTeX n <> "}{" <> escapeTeX what <> "}"
      Caption r -> "\\cvsublabel{" <> richTeX r <> "}"

    blockTeX = \case
      EntryBlock e -> entryTeX e
      Reference r ->
        "\\cvyearentry{" <> maybe "" tshow (Bib.year r) <> "}{" <> richTeX (formatReference isMe r) <> "}"
      Remark r -> "\\cvnote{" <> richTeX r <> "}"
      PageBreak -> "\\cvpagebreak"

    -- The date column is as wide as this section's longest date, so
    -- that a section of bare years leaves more room for its text than
    -- a section of exact days.
    dateWidth =
      let longest = maximum (0 : [T.length (formatPeriod Compact p) | EntryBlock e <- sectionBody s, p <- entryWhen e])
          chars = max 12 (min maxDateChars longest)
       in tshow (ceiling (fromIntegral chars * monoAdvance + 1 :: Double) :: Int) <> "pt"

    -- IBM Plex Mono is 0.6em wide; the class sets dates at 8.6pt.
    monoAdvance = 0.6 * 8.6

-- | The widest the date column gets, in characters.
maxDateChars :: Int
maxDateChars = 19

entryTeX :: Entry -> Text
entryTeX e =
  "\\cventry{" <> dates <> "}{" <> T.intercalate "%\n  " (headline : secondary) <> "}" <> details
  where
    dates = T.intercalate "\\\\" (map (breakable . escapeTeX . formatPeriod Compact) (entryWhen e))
    -- Only a date too long for the column needs somewhere to break.
    breakable d
      | T.length d > maxDateChars = T.replace "\8211" "\8211\\allowbreak " d
      | otherwise = d
    headline = richTeX (entryTitle e)
    secondary = ["\\cvline{" <> richTeX l <> "}" | l <- entryLines e, not (isEmpty l)]
    details = case [richTeX n | n <- entryNotes e, not (isEmpty n)] of
      [] -> ""
      ns -> "\n\\cvdetail{" <> T.intercalate "\\\\\n  " ns <> "}"

------------------------------------------------------------------------
-- Rich text

richTeX :: Rich -> Text
richTeX (Rich xs) = T.concat (map go xs)
  where
    go = \case
      Str t -> escapeTeX t
      Emph r -> "\\emph{" <> richTeX r <> "}"
      Strong r -> "\\textbf{" <> richTeX r <> "}"
      Code t -> "\\texttt{" <> T.replace "/" "/\\allowbreak " (escapeTeX t) <> "}"
      Math t -> "$" <> t <> "$"
      Link u r -> "\\href{" <> escapeUrl u <> "}{" <> richTeX r <> "}"
      Break -> "\\\\"

-- | Make text safe to appear in a LaTeX document.
escapeTeX :: Text -> Text
escapeTeX = T.concatMap $ \case
  '\\' -> "\\textbackslash{}"
  '{' -> "\\{"
  '}' -> "\\}"
  '$' -> "\\$"
  '&' -> "\\&"
  '%' -> "\\%"
  '#' -> "\\#"
  '_' -> "\\_"
  '~' -> "\\textasciitilde{}"
  '^' -> "\\textasciicircum{}"
  '\160' -> "~"
  c -> T.singleton c

-- | Make a URL safe as the first argument of @\\href@, even when the
-- @\\href@ is itself inside the argument of another command.
escapeUrl :: Text -> Text
escapeUrl = T.concatMap $ \case
  '%' -> "\\%"
  '#' -> "\\#"
  '&' -> "\\&"
  '_' -> "\\_"
  '~' -> "\\string~"
  '\\' -> "\\%5C"
  '{' -> "\\%7B"
  '}' -> "\\%7D"
  ' ' -> "\\%20"
  c -> T.singleton c

tshow :: Int -> Text
tshow = T.pack . show
