%% swisscv.cls — a Swiss-grid academic CV class
%% Compile with XeLaTeX (or LuaLaTeX), then Biber:
%%   xelatex cv && biber cv && xelatex cv
%% Fonts: IBM Plex Sans + IBM Plex Mono (free; https://github.com/IBM/plex).
%% Options: a4paper (default letter), accent=<HEX> (default C2381B),
%%          nobib (do not load biblatex: for documents whose citations
%%          are already formatted, using \cvyearentry)
%% License: LPPL 1.3c — use, change and share freely.
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{swisscv}[2026/12/06 v1.0 Swiss-grid academic CV]

\RequirePackage{kvoptions}
\SetupKeyvalOptions{family=swisscv,prefix=swisscv@}
\newif\ifswisscv@afour
\DeclareVoidOption{a4paper}{\swisscv@afourtrue}
\DeclareStringOption[C2381B]{accent}
\DeclareBoolOption{nobib}
\DeclareDefaultOption{\PassOptionsToClass{\CurrentOption}{article}}
\ProcessKeyvalOptions*
\LoadClass[10pt]{article}

\RequirePackage{iftex}
\ifPDFTeX\ClassError{swisscv}{Compile with LuaLaTeX or XeLaTeX}{}\fi
\RequirePackage{fontspec}
\RequirePackage{xcolor}
\RequirePackage{etoolbox}
\RequirePackage{needspace}

% ---------------------------------------------------------------- page grid
% Text block = the right-hand (content) column. Section labels hang in the
% left margin, so long sections (publication lists) break across pages.
\newlength\cvmargin        \setlength\cvmargin{0.667in}
\newlength\cvlabelwidth    \setlength\cvlabelwidth{1.375in}
\newlength\cvlabelgap      \setlength\cvlabelgap{0.25in}
\newlength\cvlabeloffset   \setlength\cvlabeloffset{\dimexpr\cvlabelwidth+\cvlabelgap\relax}
\newlength\cvdatewidth     \setlength\cvdatewidth{0.875in}
\newlength\cvdategap       \setlength\cvdategap{12pt}
\newlength\cvsectionpad    \setlength\cvsectionpad{9pt}
\newlength\cvitemsep       \setlength\cvitemsep{3pt}
\newlength\cvfullwidth

\ifswisscv@afour
  \RequirePackage[a4paper,left=2.292in,right=0.667in,top=0.6in,bottom=0.85in,footskip=0.42in]{geometry}
\else
  \RequirePackage[letterpaper,left=2.292in,right=0.667in,top=0.6in,bottom=0.85in,footskip=0.42in]{geometry}
\fi
\setlength\cvfullwidth{\dimexpr\textwidth+\cvlabeloffset\relax}
\setlength\parindent{0pt}
\setlength\parskip{0pt}
\raggedbottom

% ---------------------------------------------------------------- colour
\definecolor{cvaccent}{HTML}{\swisscv@accent}
\definecolor{cvink}{HTML}{111111}
\definecolor{cvmuted}{HTML}{4D4D4D}
\newcommand\cvaccentcolor[1]{\definecolor{cvaccent}{HTML}{#1}}

% ---------------------------------------------------------------- type
% IBM Plex names its heavier weights differently across releases
% ("IBM Plex Sans SemiBold" vs "IBM Plex Sans SmBld"); try both.
\newcommand\cv@pickfont[3]{\IfFontExistsTF{#2}{\def#1{#2}}{\def#1{#3}}}
\cv@pickfont\cv@sanssb {IBM Plex Sans SemiBold}{IBM Plex Sans SmBld}
\cv@pickfont\cv@sanssbi{IBM Plex Sans SemiBold Italic}{IBM Plex Sans SmBld Italic}
\cv@pickfont\cv@monomd {IBM Plex Mono Medium}{IBM Plex Mono Medm}
\setmainfont{IBM Plex Sans}[
  BoldFont       = \cv@sanssb,
  BoldItalicFont = \cv@sanssbi]
\setmonofont{IBM Plex Mono}[
  Ligatures      = TeX,
  BoldFont       = \cv@monomd]
\newfontfamily\cv@labelfamily{\cv@monomd}[Ligatures=TeX,LetterSpace=6]

\renewcommand\normalsize{\fontsize{9.4}{13.3}\selectfont}
\normalsize
\color{cvink}

\newlength\cv@strutht
\setlength\cv@strutht{\ht\strutbox}

\newcommand\cv@labelstyle{\cv@labelfamily\fontsize{8.25}{11}\selectfont\color{cvaccent}}
\newcommand\cv@sublabelstyle{\ttfamily\fontsize{8.25}{11}\selectfont\color{cvmuted}}
\newcommand\cv@datestyle{\ttfamily\fontsize{8.6}{13.3}\selectfont}
\newcommand\cvsmall{\ttfamily\fontsize{8.25}{11}\selectfont\color{cvmuted}}

% ---------------------------------------------------------------- header data
\def\cv@first{}\def\cv@last{}\def\cv@position{}\def\cv@affiliation{}
\def\cv@contact{}\def\cv@footleft{}\def\cv@footdate{\the\month.\the\year}
\newcommand\name[2]{\def\cv@first{#1}\def\cv@last{#2}}
\newcommand\position[1]{\def\cv@position{#1}}
\newcommand\affiliation[1]{\def\cv@affiliation{#1}}
\newcommand\contact[1]{\def\cv@contact{#1}}      % lines separated by \\
\newcommand\cvfooter[2]{\def\cv@footleft{#1}\def\cv@footdate{#2}}

% A full-width horizontal rule, from the left page margin to the right one.
\newcommand\cv@fullrule[1]{%
  \par\nointerlineskip
  \moveleft\cvlabeloffset\hbox{{\color{cvink}\rule{\cvfullwidth}{#1}}}%
  \nointerlineskip}

\newif\ifcv@firstsection
\newcommand\makecvheader{%
  \par\nointerlineskip
  \moveleft\cvlabeloffset\hbox to\cvfullwidth{%
    \begin{minipage}[b]{\dimexpr\cvfullwidth-2.2in\relax}
      {\fontsize{34.5}{32.5}\selectfont\bfseries\addfontfeatures{LetterSpace=-2.5}%
        \cv@first\\\cv@last\par}
      \vspace{7pt}
      {\fontsize{11.25}{15.5}\selectfont\cv@position\par
        {\color{cvmuted}\cv@affiliation\par}}
    \end{minipage}\hfill
    \begin{minipage}[b]{2.2in}\raggedleft
      {\ttfamily\fontsize{8.25}{12.4}\selectfont\color{cvink!85}\cv@contact\par}
    \end{minipage}}%
  \vspace{13pt}%
  \cv@fullrule{2.25pt}%
  \global\cv@firstsectiontrue}

% ---------------------------------------------------------------- sections
% Start a new page without a rule above its first section
\newcommand\cvpagebreak{\clearpage\global\cv@firstsectiontrue}

% \cvsection{Label}[optional material under the label]
\NewDocumentCommand\cvsection{m o}{%
  \par
  \ifcv@firstsection
    \global\cv@firstsectionfalse
  \else
    \vspace{\cvsectionpad}%
    \cv@fullrule{0.75pt}%
  \fi
  \Needspace{4\baselineskip}%
  \vspace{\cvsectionpad}%
  \nointerlineskip
  \vbox to 0pt{%
    \moveleft\cvlabeloffset\hbox{%
      \parbox[t]{\cvlabelwidth}{\raggedright
        \rule{0pt}{\cv@strutht}\cv@labelstyle\MakeUppercase{#1}\par
        \IfValueT{#2}{\cv@sublabelstyle #2\par}}}%
    \vss}%
  \nointerlineskip}

% Small text under a section label
\newcommand\cvsublabel[1]{{\cv@sublabelstyle #1\par}}
% A big figure with a caption, for under a label: \cvstat{124}{articles}
\newcommand\cvstat[2]{%
  \vspace{6pt}%
  {\rmfamily\fontsize{15}{16}\selectfont\bfseries\color{cvink}#1\par}%
  {\cv@sublabelstyle #2\par}}

% ---------------------------------------------------------------- entries
% \cventry{date}{text} — text on the left, date flush right in mono.
% The date may be several lines (separated by \\), and wraps if it is
% wider than \cvdatewidth.
\newcommand\cventry[2]{%
  \par\noindent
  \parbox[t]{\dimexpr\linewidth-\cvdatewidth-\cvdategap\relax}{%
    \raggedright\strut#2\strut}%
  \hfill\parbox[t]{\cvdatewidth}{\raggedleft\cv@datestyle\strut#1\strut}\par
  \vspace{\cvitemsep}}

% Inside the text of a \cventry: a secondary line (where, with whom), muted
\newcommand\cvline[1]{\\{\color{cvmuted}#1}}

% After a \cventry: its description, muted and smaller, with lines
% separated by \\. It stays clear of the date column and, unlike the
% entry itself, may break across pages (though not after its first line).
\newcommand\cvdetail[1]{%
  \par\nobreak\vspace{-\cvitemsep}%
  {\raggedright
   \rightskip=\dimexpr\cvdatewidth+\cvdategap\relax plus 1fil
   \clubpenalty=10000 \widowpenalty=10000
   \fontsize{8.4}{12.6}\selectfont\color{cvmuted}%
   \noindent\strut#1\strut\par}%
  \vspace{\cvitemsep}}

% \cvyearentry{year}{text} — year on the left (publication style)
\newlength\cv@yearcol \setlength\cv@yearcol{39pt}
\newcommand\cvyearentry[2]{%
  \par\noindent
  \makebox[\cv@yearcol][l]{\cv@datestyle#1}%
  \parbox[t]{\dimexpr\linewidth-\cv@yearcol\relax}{\raggedright\strut#2\strut}\par
  \vspace{6pt}}

% A muted note aligned with publication text
\newcommand\cvnote[1]{\par\noindent\hspace*{\cv@yearcol}{\cvsmall #1}\par\vspace{\cvitemsep}}

% ---------------------------------------------------------------- footer
\def\ps@cv{%
  \def\@oddhead{}\def\@evenhead{}%
  \def\@oddfoot{\makebox[\textwidth][r]{\hbox to\cvfullwidth{%
      \ttfamily\fontsize{7.9}{10}\selectfont\color{cvmuted}%
      \cv@footleft\hfill\cv@footdate\ \textemdash\ \two@digits{\c@page}}}}%
  \let\@evenfoot\@oddfoot}
\pagestyle{cv}

% ---------------------------------------------------------------- publications
\ifswisscv@nobib\else
\RequirePackage[backend=biber,style=numeric,sorting=ydnt,maxbibnames=99,
  giveninits=true,uniquename=false,doi=false,url=false,isbn=false,
  eprint=false,defernumbers=true]{biblatex}

% Bold your own name everywhere: \highlightauthor{Hartwell}
% Mark advisees in the .bib with  author+an = {2=advisee}  → adds *
\newtoggle{cv@isme}
\def\cv@mefamily{}
\newcommand\highlightauthor[1]{\def\cv@mefamily{#1}}
\DeclareNameFormat{cvfamilygiven}{%
  \ifdefstrequal{\namepartfamily}{\cv@mefamily}
    {\global\toggletrue{cv@isme}}{\global\togglefalse{cv@isme}}%
  \usebibmacro{name:family-given}
    {\namepartfamily}{\namepartgiveni}{\namepartprefix}{\namepartsuffix}%
  \ifitemannotation{advisee}{*}{}%
  \usebibmacro{name:andothers}}
\DeclareNameAlias{author}{cvfamilygiven}
\DeclareNameAlias{editor}{cvfamilygiven}
\renewcommand*{\mkbibcompletename}[1]{\iftoggle{cv@isme}{\textbf{#1}}{#1}\global\togglefalse{cv@isme}}
\renewcommand*{\finalnamedelim}{\addcomma\space}

\DeclareFieldFormat*{title}{#1}
\DeclareFieldFormat{pages}{#1}
\DeclareFieldFormat[article]{volume}{#1}
\renewbibmacro{in:}{}
\renewbibmacro*{issue+date}{}
\renewbibmacro*{publisher+location+date}{}
\renewbibmacro*{note+pages}{%
  \setunit{\addcomma\space}\printfield{note}%
  \setunit{\addcomma\space}\printfield{pages}\newunit}
\AtEveryBibitem{\clearfield{number}\clearfield{month}\clearlist{publisher}\clearlist{location}}

\defbibenvironment{cvbib}
  {\list{\cv@datestyle\printfield{year}}{%
     \setlength{\labelwidth}{\cv@yearcol}%
     \setlength{\labelsep}{0pt}%
     \setlength{\leftmargin}{\cv@yearcol}%
     \setlength{\itemindent}{0pt}%
     \setlength{\itemsep}{6pt}%
     \setlength{\parsep}{0pt}%
     \setlength{\topsep}{0pt}%
     \setlength{\partopsep}{0pt}%
     \renewcommand*{\makelabel}[1]{\strut##1\hfil}}%
   \raggedright}
  {\endlist}
  {\item}

% \cvpublications[<biblatex filters>], e.g. [keyword=selected] or [type=article]
\newcommand\cvpublications[1][]{%
  \par\printbibliography[env=cvbib,heading=none,#1]\par\vspace{\cvitemsep}}

% A CV lists every entry in the .bib; filter with \cvpublications[...]
\AtBeginDocument{\nocite{*}}
\fi
\AtEndPreamble{\RequirePackage[hidelinks]{hyperref}}
\endinput
