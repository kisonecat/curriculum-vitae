{-# LANGUAGE TemplateHaskell #-}

-- | The command-line program that turns 'CV's into files.
--
-- > main :: IO ()
-- > main = cvMain [("cv", fullVita), ("cv-short", shortVita)]
--
-- For each named document this writes @NAME.html@ and @NAME.pdf@,
-- the PDF by way of @tex/NAME.tex@ and XeLaTeX.  The document class
-- is carried inside the program, so the output directory is
-- self-contained and the program can be run from anywhere.
module CV.Main
  ( cvMain
  ) where

import CV.Date
import CV.Document
import CV.Render.Html
import CV.Render.LaTeX
import Control.Monad (forM_, unless, when)
import Data.ByteString qualified as BS
import Data.FileEmbed (embedFile, makeRelativeToProject)
import Data.Text qualified as T
import Data.Text.Encoding qualified as T
import Data.Time (getCurrentTime, toGregorian, utctDay)
import System.Directory (copyFile, createDirectoryIfMissing, findExecutable, removeFile, doesFileExist)
import System.Environment (getArgs, getProgName)
import System.Exit (ExitCode (..), exitFailure, exitSuccess)
import System.FilePath ((<.>), (</>))
import System.IO (hPutStrLn, stderr)
import System.Process (CreateProcess (..), proc, readCreateProcessWithExitCode)

-- | @swisscv.cls@, as it was when this program was compiled.
documentClass :: BS.ByteString
documentClass = $(makeRelativeToProject "swisscv/swisscv.cls" >>= embedFile)

data Options = Options
  { outDir :: FilePath
  , makePdf :: Bool
  , makeFragment :: Bool
  , asOf :: Maybe Date
  , chosen :: [String]
  }

usage :: String -> [String] -> String
usage prog names =
  unlines
    [ "Usage: " ++ prog ++ " [OPTIONS] [DOCUMENT...]"
    , ""
    , "Documents: " ++ unwords names ++ "  (default: all)"
    , ""
    , "Options:"
    , "  -o, --out DIR     where to write (default: _build)"
    , "      --no-pdf      write the .tex and .html but do not run XeLaTeX"
    , "      --fragment    also write NAME.fragment.html, for embedding in a page"
    , "      --date YYYY-MM   the \"as of\" date in the footer (default: this month)"
    , "  -h, --help        show this message"
    ]

-- | Build the named documents according to the command line.
cvMain :: [(String, CV)] -> IO ()
cvMain documents = do
  prog <- getProgName
  args <- getArgs
  let names = map fst documents
      die msg = hPutStrLn stderr (prog ++ ": " ++ msg ++ "\n\n" ++ usage prog names) >> exitFailure
      parse opts = \case
        [] -> pure opts
        (flag : rest)
          | flag `elem` ["-h", "--help"] -> putStr (usage prog names) >> exitSuccess
          | flag `elem` ["-o", "--out"], (dir : rest') <- rest -> parse opts {outDir = dir} rest'
          | flag == "--no-pdf" -> parse opts {makePdf = False} rest
          | flag == "--fragment" -> parse opts {makeFragment = True} rest
          | flag == "--date", (d : rest') <- rest ->
              maybe (die ("cannot read the date " ++ show d)) (\date -> parse opts {asOf = Just date} rest') (readDate d)
          | take 1 flag == "-" -> die ("unknown option " ++ flag)
          | flag `elem` names -> parse opts {chosen = chosen opts ++ [flag]} rest
          | otherwise -> die ("no document called " ++ show flag)
  opts <- parse (Options "_build" True False Nothing []) args
  today <- thisMonth
  let wanted = [d | d@(name, _) <- documents, null (chosen opts) || name `elem` chosen opts]
      dated doc = doc {cvAsOf = maybe (maybe (Just today) Just (asOf opts)) Just (cvAsOf doc)}
  createDirectoryIfMissing True (outDir opts </> "tex")
  BS.writeFile (outDir opts </> "tex" </> "swisscv.cls") documentClass
  forM_ wanted $ \(name, doc) -> build opts name (dated doc)

build :: Options -> String -> CV -> IO ()
build opts name doc = do
  let dir = outDir opts
      html = dir </> name <.> "html"
      tex = dir </> "tex" </> name <.> "tex"
      pdf = dir </> name <.> "pdf"
      htmlOptions = defaultHtmlOptions {pdfLink = if makePdf opts then Just (T.pack (name <.> "pdf")) else Nothing}
  writeUtf8 html (renderHtml htmlOptions doc)
  wrote html
  when (makeFragment opts) $ do
    let fragment = dir </> name <.> "fragment" <.> "html"
    writeUtf8 fragment (renderHtml htmlOptions {standalone = False} doc)
    wrote fragment
  writeUtf8 tex (renderLaTeX doc)
  wrote tex
  when (makePdf opts) $ do
    xelatex (dir </> "tex") name
    copyFile (dir </> "tex" </> name <.> "pdf") pdf
    forM_ ["aux", "log", "out", "pdf"] $ \ext -> do
      let f = dir </> "tex" </> name <.> ext
      exists <- doesFileExist f
      when exists (removeFile f)
    wrote pdf
  where
    wrote f = putStrLn ("wrote " ++ f)

-- | Always UTF-8, whatever the locale says (a Nix build has none).
writeUtf8 :: FilePath -> T.Text -> IO ()
writeUtf8 path = BS.writeFile path . T.encodeUtf8

-- | Run XeLaTeX twice (the second pass settles page references),
-- quietly unless it fails.
xelatex :: FilePath -> String -> IO ()
xelatex dir name = do
  found <- findExecutable "xelatex"
  when (found == Nothing) $ do
    hPutStrLn stderr "xelatex is not on the PATH: run inside `nix develop`, use `nix run`, or pass --no-pdf"
    exitFailure
  forM_ [1 :: Int, 2] $ \_ -> do
    let cmd = (proc "xelatex" ["-interaction=nonstopmode", "-halt-on-error", name <.> "tex"]) {cwd = Just dir}
    (code, out, err) <- readCreateProcessWithExitCode cmd ""
    unless (code == ExitSuccess) $ do
      hPutStrLn stderr (unlines (lastN 40 (lines out)) ++ err)
      hPutStrLn stderr ("xelatex failed on " ++ dir </> name <.> "tex")
      exitFailure
  where
    lastN n xs = drop (length xs - n) xs

thisMonth :: IO Date
thisMonth = do
  (y, m, _) <- toGregorian . utctDay <$> getCurrentTime
  pure (Date (fromInteger y) (InMonth m))

-- | @2026-12@ or @2026-12-06@.
readDate :: String -> Maybe Date
readDate s = case map T.unpack (T.splitOn "-" (T.pack s)) of
  [y, m] | Just y' <- int y, Just m' <- int m, m' >= 1, m' <= 12 -> Just (Date y' (InMonth m'))
  [y, m, d] | Just y' <- int y, Just m' <- int m, Just d' <- int d, m' >= 1, m' <= 12 -> Just (Date y' (OnDay m' d'))
  _ -> Nothing
  where
    int t = case reads t of
      [(n, "")] -> Just n
      _ -> Nothing
