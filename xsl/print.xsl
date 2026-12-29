<?xml version="1.0"?>
<!DOCTYPE xsl:stylesheet [
  <!ENTITY % entities SYSTEM "./core/entities.ent"> %entities;
]>
<!-- PDF styling. Fonts and drawing colors are in source/docinfo.ptx. -->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" version="1.0">
<xsl:import href="./core/pretext-latex.xsl"/>
<xsl:output method="text"/>

<!-- Preamble -->
<xsl:param name="latex.preamble.late">
\usepackage{varwidth}
\tcbuselibrary{skins,breakable}
\definecolor{navy}{HTML}{264564}
\definecolor{boxslate}{HTML}{577390}
\definecolor{boxred}{HTML}{A13838}
\definecolor{endgray}{RGB}{116,126,134}
\renewcommand{\divisionfont}{\color{navy}}
% No transparent fills: they make text print fuzzy
\tcbset{bwminimalstyle/.style={size=minimal, boxrule=-0.3pt,
  frame empty, interior empty, colframe=white, colback=white,
  colbacktitle=white, coltitle=black}}
% Stem-and-leaf plots: no border
\tcbset{programboxstyle/.append style={colframe=white, leftrule=0pt}}
% Space around displayed math
\makeatletter
\g@addto@macro\normalsize{%
  \setlength\abovedisplayskip{6pt plus 2pt minus 3pt}%
  \setlength\belowdisplayskip{6pt plus 2pt minus 3pt}%
  \setlength\abovedisplayshortskip{6pt plus 2pt minus 3pt}%
  \setlength\belowdisplayshortskip{6pt plus 2pt minus 3pt}}
% Keep a list with the line above it; no single lines at page breaks
\@beginparpenalty=10000
\clubpenalty=10000 \@clubpenalty=10000 \widowpenalty=10000
% Equation that starts a paragraph: no blank line above
\newcommand{\pullup}{\ifvmode\if@inlabel\else\if@noskipsec\else\if@endpe\else
  \nobreak\vskip-\baselineskip\vskip-\parskip\fi\fi\fi\fi}
% Equation that ends a paragraph: even space below, before text or a box
\def\eqend#1\ignorespaces\fi{#1\fi\eqendcheck}
\newcommand{\eqendcheck}{\@ifnextchar\par{\par\vskip-0.5\parskip}{%
  \@ifnextchar\begin{\par}{\ignorespaces}}}
\AddToHook{env/align*/before}{\pullup}\AddToHook{env/align*/after}{\eqend}
\AddToHook{env/gather*/before}{\pullup}\AddToHook{env/gather*/after}{\eqend}
\AddToHook{env/equation*/before}{\pullup}\AddToHook{env/equation*/after}{\eqend}
\setlength{\jot}{4.5pt}
% Never split an equation across pages
\allowdisplaybreaks[0]
\makeatother
% An exercise that opens with a list: a) on the same line as the number
\newcommand{\listonfirstline}{\par\nobreak\vskip-\baselineskip\vskip-\parskip\vskip0pt
  \setlist[enumerate,1]{topsep=0pt, partopsep=0pt}}
% Shrink a table that is wider than the text
\newsavebox{\tablebox}
\newcommand{\fittable}[1]{\sbox{\tablebox}{#1}%
  \ifdim\wd\tablebox>\linewidth \resizebox{\linewidth}{!}{\usebox{\tablebox}}%
  \else \usebox{\tablebox}\fi}
% A table that starts a list item: top row level with the label
\newcommand{\itemtable}[1]{\leavevmode
  \raisebox{\dimexpr\ht\strutbox-\height}{\fittable{#1}}\par\smallskip}
% Lists: parts closer together than exercises
\setlist{topsep=2pt plus 1pt, partopsep=0pt, itemsep=0pt, parsep=3.5pt plus 1pt}
\tcbset{exercisespacingstyle/.style={before skip={1.8ex plus 0.6ex}}}
% Headings: same space above every subsection; number gap as in sections
\RenewDocumentEnvironment{introduction}{m}
  {\notblank{#1}{\noindent\textbf{#1}\space}{}}{\par}
\titleformat{\subsubsection}[hang]
  {\divisionfont\normalsize\bfseries}{\thesubsubsection}{1ex}{#1}
% No heading alone at the bottom of a page
\usepackage{needspace}
\AddToHook{cmd/section/before}{\Needspace*{10\baselineskip}}
\AddToHook{cmd/subsection/before}{\Needspace*{8\baselineskip}}
\AddToHook{cmd/subsubsection/before}{\Needspace*{8\baselineskip}}
% Chapter openers fit on one page
\titleformat{\chapter}[display]
  {\divisionfont\huge\bfseries}{\divisionnameptx\space\thechapter}{10pt}{\Huge#1}
\titlespacing*{\chapter}{0pt}{20pt}{28pt}
\AddToHook{cmd/section/before}{\ifnum\value{chapter}>0
  \ifnum\value{section}=0 \clearpage\fi\fi}
% No "Back Matter" line in the contents
\AtBeginDocument{\let\tocline\addcontentsline
  \renewcommand{\addcontentsline}[3]{\ifstrequal{#2}{part}{}{\tocline{#1}{#2}{#3}}}}
% Title pages: large navy title, small gray date
\renewcommand{\titlepagefont}{%
  \renewcommand{\Huge}{\fontsize{36}{42}\selectfont\bfseries\color{navy}}}
\newcommand{\titledate}[1]{{\normalsize\color{endgray}#1}}
% Introduction, Attributions, Contents: less space around the title
\titlespacing*{name=\chapter,numberless}{0pt}{0pt}{20pt}
% Keep the contents on one page
\titlecontents{chapter}[0pt]{\contentsmargin{0em}\addvspace{0.7pc}\contentsfont\bfseries}
  {\large\thecontentslabel\enspace}{\large}{\hfill\bfseries\thecontentspage}[\addvspace{0.3pc}]
</xsl:param>

<!-- The home page's cover photo stays out of the PDF -->
<xsl:template match="book/introduction"/>

<!-- Title page date -->
<xsl:template match="bibinfo/date" mode="title-page">
  <xsl:text>[3\baselineskip]&#xa;\titledate{</xsl:text>
  <xsl:apply-templates/>
  <xsl:text>}\\</xsl:text>
</xsl:template>

<!-- Exercises that open with a list -->
<xsl:template match="exercise/statement/*[1][self::p]/ol[not(preceding-sibling::*) and not(preceding-sibling::text()[normalize-space()])]">
  <xsl:text>\listonfirstline&#xa;</xsl:text>
  <xsl:apply-imports/>
</xsl:template>

<!-- Objectives: like definitions, in slate; stay with the text that follows -->
<xsl:template match="objectives" mode="tcb-style">
  <xsl:text>enhanced, unbreakable, sharp corners,
    colback=white, colframe=boxslate, coltitle=white,
    boxrule=0pt, leftrule=0.8pt, bottomrule=0.8pt,
    left=9pt, right=6pt, top=5pt, bottom=6pt,
    before skip={2ex plus 0.6ex}, after={\par\nobreak\vskip 1.2ex plus 0.4ex\relax},
    fonttitle=\blocktitlefont\upshape\bfseries,
    attach boxed title to top left, varwidth boxed title*=0pt,
    boxed title style={sharp corners, colback=boxslate, colframe=boxslate,
      boxrule=0pt, left=6pt, right=6pt, top=2.5pt, bottom=2.5pt},
    before upper app={\setlist[itemize]{itemsep=2pt, parsep=0pt, topsep=2pt}}, </xsl:text>
</xsl:template>

<!-- Definitions, facts, and principles: title tab, rule at left and bottom -->
<xsl:template match="&DEFINITION-LIKE;|&THEOREM-LIKE;|&AXIOM-LIKE;" mode="tcb-style">
  <xsl:text>enhanced, unbreakable, sharp corners,
    colback=white, colframe=navy, coltitle=white,
    boxrule=0pt, leftrule=0.8pt, bottomrule=0.8pt,
    left=9pt, right=0pt, top=7pt, bottom=6pt,
    before skip={2.6ex plus 0.6ex}, after skip={2.6ex plus 0.6ex},
    fonttitle=\blocktitlefont\upshape\bfseries,
    attach boxed title to top left, varwidth boxed title*=0pt,
    boxed title style={sharp corners, colback=navy, colframe=navy,
      boxrule=0pt, left=6pt, right=6pt, top=2.5pt, bottom=2.5pt},
    fontupper=\normalfont, before upper app={\setparstyle}, </xsl:text>
</xsl:template>

<!-- Examples: no box, navy title, small square at the end -->
<xsl:template match="&EXAMPLE-LIKE;" mode="tcb-style">
  <xsl:text>enhanced, breakable, size=minimal, frame hidden, interior hidden,
    boxrule=0pt, left=0pt, right=0pt, top=0pt, bottom=0pt,
    before skip={2.8ex plus 0.6ex}, after skip={3.2ex plus 0.6ex},
    coltitle=navy, fonttitle=\blocktitlefont\upshape\bfseries,
    toptitle=0pt, bottomtitle=6pt, titlerule=0pt,
    before upper app={\setparstyle},
    overlay unbroken and last={\draw[endgray, line width=0.6pt]
      ([yshift=-3pt]frame.south east) rectangle ++(-4.5pt,-4.5pt);}, </xsl:text>
</xsl:template>

<!-- Keep "Solution." with a side-by-side that follows it -->
<xsl:template match="solution/*[1][self::sidebyside]">
  <xsl:text>\par\nobreak&#xa;</xsl:text>
  <xsl:apply-imports/>
</xsl:template>

<!-- Tables: never wider than the text -->
<xsl:template match="tabular[not(ancestor::sidebyside or @margins or @width)]">
  <xsl:variable name="first-in-item" select="parent::li and not(preceding-sibling::*)"/>
  <!-- One-row table after a label such as "Section A:" goes on the label's line -->
  <xsl:variable name="after-label" select="count(row) = 1
    and preceding-sibling::*[1][self::p][alert][normalize-space(.) = normalize-space(alert)]"/>
  <xsl:choose>
    <xsl:when test="$after-label">\quad\fittable{%&#xa;</xsl:when>
    <xsl:when test="$first-in-item">\itemtable{%&#xa;</xsl:when>
    <xsl:when test="parent::table">\centering\fittable{%&#xa;</xsl:when>
    <xsl:otherwise>\begin{center}\fittable{%&#xa;</xsl:otherwise>
  </xsl:choose>
  <xsl:apply-templates select="." mode="tabular-inclusion"/>
  <xsl:text>}%&#xa;</xsl:text>
  <xsl:if test="$after-label">\par&#xa;</xsl:if>
  <xsl:if test="not($first-in-item or $after-label or parent::table)">\end{center}%&#xa;</xsl:if>
</xsl:template>

<!-- Arguments (P1, P2, C) with long premises: wrap them -->
<xsl:template match="tabular[row/cell/alert = 'P1:' and row/cell[string-length(normalize-space(.)) &gt; 70]]" mode="tabular-inclusion">
  <xsl:variable name="table"><xsl:apply-imports/></xsl:variable>
  <xsl:value-of select="substring-before($table, '{ll}')"/>
  <xsl:text>{l>{\raggedright\arraybackslash}p{\dimexpr\linewidth-4.5em}}</xsl:text>
  <xsl:value-of select="substring-after($table, '{ll}')"/>
</xsl:template>

<!-- Tables with stacked fractions: taller rows -->
<xsl:template match="tabular[contains(., '\frac')]" mode="tabular-inclusion">
  <xsl:text>{\renewcommand{\arraystretch}{</xsl:text>
  <xsl:choose>
    <xsl:when test=".//line">1.15</xsl:when>
    <xsl:otherwise>1.35</xsl:otherwise>
  </xsl:choose>
  <xsl:text>}%&#xa;</xsl:text>
  <xsl:apply-imports/>
  <xsl:text>}%&#xa;</xsl:text>
</xsl:template>

<!-- Notes: light red, bar at left -->
<xsl:template match="&REMARK-LIKE;" mode="tcb-style">
  <xsl:text>enhanced, unbreakable, runintitlestyle, after title={\space}, sharp corners,
    colback=boxred!6, colframe=boxred, coltitle=black,
    boxrule=0pt, leftrule=3pt,
    left=8pt, right=8pt, top=5pt, bottom=5pt,
    before skip={2.6ex plus 0.6ex}, after skip={2.6ex plus 0.6ex},
    before upper app={\setparstyle}, </xsl:text>
</xsl:template>

<!-- Tips and key ideas: light slate box -->
<xsl:template match="assemblage" mode="tcb-style">
  <xsl:text>unbreakable, size=normal, colback=boxslate!9, colbacktitle=boxslate!9,
    colframe=boxslate, coltitle=black, boxrule=0.6pt, arc=2pt, titlerule=0pt, toptitle=4pt,
    fonttitle=\blocktitlefont\bfseries,
    before skip={2.6ex plus 0.6ex}, after skip={2.6ex plus 0.6ex}, </xsl:text>
</xsl:template>

<!-- Figures: caption at left -->
<xsl:template match="figure" mode="tcb-style">
  <xsl:text>bwminimalstyle, middle=1ex, fontlower=\blocktitlefont,
    halign lower=flush left,
    before skip={2ex plus 0.5ex}, after skip={2ex plus 0.5ex}</xsl:text>
</xsl:template>

<!-- Stem-and-leaf listings: title at left, clear of the plot -->
<xsl:template match="listing" mode="tcb-style">
  <xsl:text>bwminimalstyle, bottomtitle=1.5ex, fonttitle=\blocktitlefont,
    middle=1.5ex, fontlower=\blocktitlefont,
    halign lower=flush left,
    before skip={2ex plus 0.5ex}, after skip={2ex plus 0.5ex}</xsl:text>
</xsl:template>

<!-- Drawings with a set print width; the rest use @width -->
<xsl:template match="image" mode="print-width"/>
<xsl:template match="image[contains(latex-image, 'FIGWIDTH 5.5in')]" mode="print-width">5.1in</xsl:template>
<xsl:template match="image[@xml:id = 'img-ex-counting-tree-2-step']" mode="print-width">2.2in</xsl:template>
<!-- Probability trees -->
<xsl:template match="image[contains(latex-image, '[edge label=')]" mode="print-width">2.7in</xsl:template>
<!-- Venn diagrams: three sets, then one or two -->
<xsl:template match="image[contains(latex-image, 'venndiagram3sets')]" mode="print-width">2.1in</xsl:template>
<xsl:template match="image[contains(latex-image, 'venndiagram2sets')
    or contains(latex-image, 'circle (0.75)')
    or contains(latex-image, 'circle (1)')
    or contains(latex-image, 'circle (5)')]" mode="print-width">1.75in</xsl:template>

<!-- \figfit (docinfo.ptx) scales a drawing and evens out its label size -->
<xsl:template match="image[latex-image]" mode="image-inclusion">
  <xsl:variable name="print-width">
    <xsl:apply-templates select="." mode="print-width"/>
  </xsl:variable>
  <xsl:text>\figfit</xsl:text>
  <xsl:if test="$print-width != ''">
    <xsl:value-of select="concat('[', $print-width, ']')"/>
  </xsl:if>
  <xsl:text>{%&#xa;</xsl:text>
  <xsl:apply-templates select="latex-image"/>
  <xsl:text>}%&#xa;</xsl:text>
</xsl:template>

<!-- Other images: web widths are too big in print, so cap them -->
<xsl:template match="image[not(ancestor::sidebyside)]">
  <xsl:variable name="print-width">
    <xsl:apply-templates select="." mode="print-width"/>
  </xsl:variable>
  <xsl:variable name="web-width" select="number(translate(@width, '%', ''))"/>
  <xsl:variable name="percent">
    <xsl:choose>
      <xsl:when test="$print-width != '' or not(@width)">100</xsl:when>
      <xsl:when test="$web-width &gt; 88"><xsl:value-of select="$web-width"/></xsl:when>
      <xsl:when test="$web-width &gt; 60">62</xsl:when>
      <xsl:when test="$web-width &gt; 42">42</xsl:when>
      <xsl:otherwise><xsl:value-of select="$web-width"/></xsl:otherwise>
    </xsl:choose>
  </xsl:variable>
  <xsl:variable name="margin" select="(100 - $percent) div 200"/>
  <xsl:value-of select="concat('\begin{image}{', $margin, '}{',
    $percent div 100, '}{', $margin, '}{}%&#xa;')"/>
  <xsl:apply-templates select="." mode="image-inclusion"/>
  <xsl:text>\end{image}%&#xa;</xsl:text>
</xsl:template>

</xsl:stylesheet>
