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
% Space around displayed math
\makeatletter
\g@addto@macro\normalsize{%
  \setlength\abovedisplayskip{6pt plus 2pt minus 3pt}%
  \setlength\belowdisplayskip{6pt plus 2pt minus 3pt}%
  \setlength\abovedisplayshortskip{3pt plus 2pt}%
  \setlength\belowdisplayshortskip{5pt plus 2pt minus 2pt}}
% Keep a list with the line above it; no single lines at page breaks
\@beginparpenalty=10000
\clubpenalty=10000 \@clubpenalty=10000 \widowpenalty=10000
\makeatother
</xsl:param>

<!-- The home page's cover photo stays out of the PDF -->
<xsl:template match="book/introduction"/>

<!-- Definitions and facts: title tab, rule at left and bottom -->
<xsl:template match="&DEFINITION-LIKE;|&THEOREM-LIKE;" mode="tcb-style">
  <xsl:text>enhanced, unbreakable, sharp corners,
    colback=white, colframe=navy, coltitle=white,
    boxrule=0pt, leftrule=0.8pt, bottomrule=0.8pt,
    left=9pt, right=0pt, top=7pt, bottom=6pt,
    before skip={2.6ex plus 0.6ex}, after skip={2.6ex plus 0.6ex},
    fonttitle=\blocktitlefont\upshape\bfseries,
    attach boxed title to top left, varwidth boxed title*=0pt,
    boxed title style={sharp corners, colback=navy, colframe=navy,
      boxrule=0pt, left=6pt, right=6pt, top=2.5pt, bottom=2.5pt},
    before upper app={\setparstyle}, </xsl:text>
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

<!-- Notes: light red, bar at left -->
<xsl:template match="&REMARK-LIKE;" mode="tcb-style">
  <xsl:text>enhanced, runintitlestyle, after title={\space}, sharp corners,
    colback=boxred!6, colframe=boxred, coltitle=black,
    boxrule=0pt, leftrule=3pt,
    left=8pt, right=8pt, top=5pt, bottom=5pt,
    before skip={2.6ex plus 0.6ex}, after skip={2.6ex plus 0.6ex},
    before upper app={\setparstyle}, </xsl:text>
</xsl:template>

<!-- Tips and key ideas: light slate box, centered title -->
<xsl:template match="assemblage" mode="tcb-style">
  <xsl:text>size=normal, colback=boxslate!9, colbacktitle=boxslate!9,
    colframe=boxslate, coltitle=black, boxrule=0.6pt, arc=2pt, titlerule=0pt,
    center title, fonttitle=\blocktitlefont\bfseries,
    before skip={2.6ex plus 0.6ex}, after skip={2.6ex plus 0.6ex}, </xsl:text>
</xsl:template>

<!-- Figures: caption at left -->
<xsl:template match="figure" mode="tcb-style">
  <xsl:text>bwminimalstyle, middle=1ex, fontlower=\blocktitlefont,
    halign lower=flush left,
    before skip={2ex plus 0.5ex}, after skip={2ex plus 0.5ex}</xsl:text>
</xsl:template>

<!-- Drawings with a set print width; the rest use @width -->
<xsl:template match="image" mode="print-width"/>
<xsl:template match="image[contains(latex-image, 'FIGWIDTH 5.5in')]" mode="print-width">5.5in</xsl:template>
<!-- Probability trees -->
<xsl:template match="image[contains(latex-image, 'edge label/.style={pos=0.55')]" mode="print-width">2.7in</xsl:template>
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
