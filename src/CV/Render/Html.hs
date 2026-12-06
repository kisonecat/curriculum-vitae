{-# LANGUAGE TemplateHaskell #-}

-- | Rendering a 'CV' as a web page.
--
-- The page mirrors the PDF's grid (labels in the margin, dates in a
-- column on the right) and carries its own stylesheet, so the result
-- is a single file.  Mathematics is converted to MathML, which
-- browsers display natively: no JavaScript is involved.
module CV.Render.Html
  ( HtmlOptions (..)
  , defaultHtmlOptions
  , renderHtml
  , stylesheet
  ) where

import CV.Bib qualified as Bib
import CV.Bib.Format (formatReference)
import CV.Date
import CV.Document
import CV.Rich
import Control.Monad (forM_, unless)
import Data.Char (isAlphaNum)
import Data.FileEmbed (embedFile, makeRelativeToProject)
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.Encoding qualified as T
import Data.Text.Lazy qualified as TL
import Lucid
import Text.TeXMath (DisplayType (..), readTeX, writeMathML)
import Text.XML.Light (showElement)

data HtmlOptions = HtmlOptions
  { standalone :: Bool
    -- ^ a complete page, or just the @\<div class="cv"\>@ to drop
    -- into a page of your own (bring 'stylesheet' along)
  , pdfLink :: Maybe Text
    -- ^ where the PDF version can be downloaded, if anywhere
  , webFonts :: Bool
    -- ^ load IBM Plex from Google Fonts; otherwise use it only if the
    -- reader has it installed
  }

defaultHtmlOptions :: HtmlOptions
defaultHtmlOptions = HtmlOptions {standalone = True, pdfLink = Nothing, webFonts = True}

-- | The CSS for the page (@assets/cv.css@).
stylesheet :: Text
stylesheet = T.decodeUtf8 $(makeRelativeToProject "assets/cv.css" >>= embedFile)

renderHtml :: HtmlOptions -> CV -> Text
renderHtml opts doc
  | standalone opts = TL.toStrict (renderText page)
  | otherwise = TL.toStrict (renderText body)
  where
    who = cvPerson doc
    fullName = firstName who <> " " <> lastName who
    isMe n = Bib.family n == lastName who

    page = doctypehtml_ $ do
      head_ $ do
        meta_ [charset_ "utf-8"]
        meta_ [name_ "viewport", content_ "width=device-width, initial-scale=1"]
        meta_ [name_ "author", content_ fullName]
        title_ (toHtml (fullName <> " \8212 Curriculum Vitae"))
        if webFonts opts
          then do
            link_ [rel_ "preconnect", href_ "https://fonts.googleapis.com"]
            link_ [rel_ "preconnect", href_ "https://fonts.gstatic.com", crossorigin_ ""]
            link_
              [ rel_ "stylesheet"
              , href_ "https://fonts.googleapis.com/css2?family=IBM+Plex+Mono:wght@400;500&family=IBM+Plex+Sans:ital,wght@0,400;0,600;1,400;1,600&display=swap"
              ]
          else pure ()
        style_ stylesheet
      body_ body

    body = div_ [class_ "cv"] $ do
      header_ [class_ "cv-header"] $ do
        div_ [class_ "cv-identity"] $ do
          h1_ [class_ "cv-name"] $ do
            span_ (toHtml (firstName who))
            " "
            span_ (toHtml (lastName who))
          unless (isEmpty (position who)) $ p_ [class_ "cv-position"] (richHtml (position who))
          unless (isEmpty (affiliation who)) $ p_ [class_ "cv-affiliation"] (richHtml (affiliation who))
        address_ [class_ "cv-contact"] $ do
          forM_ (contact who) (div_ . richHtml)
          forM_ (pdfLink opts) $ \href -> div_ (a_ [href_ href] "Download PDF")
      forM_ (cvSections doc) (sectionHtml isMe)
      footer_ [class_ "cv-footer"] $ do
        span_ (toHtml (lastName who <> " / CV"))
        forM_ (cvAsOf doc) (span_ . toHtml . monthYear)

sectionHtml :: (Bib.Name -> Bool) -> Section -> Html ()
sectionHtml isMe s =
  section_ [class_ "cv-section", id_ (slug (sectionTitle s))] $ do
    div_ [class_ "cv-label"] $ do
      h2_ (toHtml (sectionTitle s))
      forM_ (sectionAside s) $ \case
        Stat n what -> p_ [class_ "cv-stat"] $ do
          strong_ (toHtml n)
          " "
          span_ (toHtml what)
        Caption r -> p_ [class_ "cv-caption"] (richHtml r)
    div_ [class_ "cv-body"] $
      forM_ (sectionBody s) $ \case
        EntryBlock e -> entryHtml e
        Reference r -> div_ [class_ "cv-pub"] $ do
          span_ [class_ "cv-year"] (maybe mempty (toHtml . show) (Bib.year r))
          p_ (richHtml (formatReference isMe r))
        Remark r -> p_ [class_ "cv-remark"] (richHtml r)
        PageBreak -> pure ()

entryHtml :: Entry -> Html ()
entryHtml e =
  div_ [class_ "cv-entry"] $ do
    div_ [class_ "cv-text"] $ do
      div_ [class_ "cv-title"] (richHtml (entryTitle e))
      forM_ (present (entryLines e)) (div_ [class_ "cv-line"] . richHtml)
      forM_ (present (entryNotes e)) (div_ [class_ "cv-note"] . richHtml)
    div_ [class_ "cv-date"] $
      forM_ (entryWhen e) (div_ . toHtml . formatPeriod Compact)
  where
    present = filter (not . isEmpty)

richHtml :: Rich -> Html ()
richHtml (Rich xs) = mapM_ go xs
  where
    go = \case
      Str t -> toHtml t
      Emph r -> em_ (richHtml r)
      Strong r -> strong_ (richHtml r)
      Code t -> code_ (toHtml t)
      Math t -> mathHtml t
      Link u r -> a_ [href_ u] (richHtml r)
      Break -> br_ []

-- | TeX to MathML; if the TeX is beyond the converter, show the source.
mathHtml :: Text -> Html ()
mathHtml t = case readTeX t of
  Right exps -> toHtmlRaw (showElement (writeMathML DisplayInline exps))
  Left _ -> code_ [class_ "cv-tex"] (toHtml t)

-- | @"Awards, Fellowships, Grants"@ becomes @"awards-fellowships-grants"@.
slug :: Text -> Text
slug = T.intercalate "-" . T.words . T.map (\c -> if isAlphaNum c then c else ' ') . T.toLower
