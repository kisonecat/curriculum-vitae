-- | Formatting a bibliography entry as a citation.
--
-- The result is 'Rich' text, so the PDF and the web page show exactly
-- the same citation: there is no @.bst@ file or biber run to keep in
-- step with an HTML formatter.
--
-- The layout follows the one @swisscv.cls@ uses:
--
-- > Hartwell, M. L., Osei, K. Persistent jet-stream waviness. Nature Geoscience 17, 412–419.
module CV.Bib.Format
  ( formatReference
  , formatName
  , initials
  ) where

import CV.Bib
import CV.Bib.TeX (detex, detexPlain)
import CV.Rich
import Data.Char (isDigit)
import Data.Text (Text)
import Data.Text qualified as T

-- | @formatReference isMe entry@: the citation, with the names that
-- satisfy @isMe@ in bold and the title linked to the paper.
formatReference :: (Name -> Bool) -> BibEntry -> Rich
formatReference isMe e =
  sepBy (text " ") (map sentence [who, what, container, publisher, note])
  where
    get name = detex <$> field name e
    getPlain name = detexPlain <$> field name e
    orEmpty = maybe mempty id

    who = names (authors e)
    names = commas . map (\n -> (if isMe n then strong else id) (text (formatName n)))

    what = maybe id link (href e) (title e)

    container = case entryType e of
      "article" ->
        commas [orEmpty (emph <$> get "journal") <+> text issue, text pages]
      t | t `elem` ["incollection", "inproceedings", "conference", "inbook"] ->
        commas
          [ text "In " <> orEmpty (emph <$> get "booktitle")
          , if null (editors e) then mempty else text "ed. by " <> names (editors e)
          , text pages
          ]
      _ -> mempty

    -- "24(4)"; placeholder zeros and non-numeric issue names are dropped.
    issue =
      let real v = not (T.null v) && v /= "0" && T.all (\c -> isDigit c || c `elem` ("-–/" :: String)) v
          vol = maybe "" id (getPlain "volume")
          num = dashes (maybe "" id (getPlain "number"))
       in (if real vol then vol else "") <> (if real num then "(" <> num <> ")" else "")

    -- A book's "pages" is its length, which a CV does not need.
    pages
      | entryType e `elem` ["book", "phdthesis", "mastersthesis"] = ""
      | otherwise = dashes (maybe "" id (getPlain "pages"))

    publisher
      | entryType e == "article" = mempty
      | otherwise = commas [orEmpty (get "publisher"), orEmpty (get "address")]

    note = orEmpty (get "note")

-- | End with a full stop, unless the text already ends a sentence.
sentence :: Rich -> Rich
sentence r
  | isEmpty r = r
  | endsWithAny ".?!" r = r
  | otherwise = r <> text "."

-- | A hyphen between page numbers becomes an en dash.
dashes :: Text -> Text
dashes = T.replace "-" "\8211" . T.replace "--" "-" . T.replace "\8211" "-"

-- | @Family, G. N.@
formatName :: Name -> Text
formatName n =
  T.intercalate ", " (filter (not . T.null) [T.unwords (filter (not . T.null) [family n, suffix n]), initials (given n)])

-- | @"Jean-François Marie"@ becomes @"J.-F. M."@
initials :: Text -> Text
initials = T.intercalate "\160" . map word . T.words
  where
    word = T.intercalate "-" . map initial . filter (not . T.null) . T.splitOn "-"
    initial w = T.take 1 w <> "."
