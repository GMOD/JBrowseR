
<!-- README.md is generated from README.Rmd. Please edit that file -->

# JBrowseR <img src='man/figures/logo.png' align="right" height="136" />

<!-- badges: start -->

[![R-CMD-check](https://github.com/GMOD/JBrowseR/workflows/R-CMD-check/badge.svg)](https://github.com/gmod/JBrowseR/actions)
[![Open In
Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/GMOD/JBrowseR/blob/main/examples/JBrowseR_colab.ipynb)
<!-- badges: end -->

JBrowseR provides an R interface to the [JBrowse
2](https://jbrowse.org/jb2/) genome browser. It renders the interactive,
GPU-accelerated JBrowse 2 linear genome view as an
[htmlwidget](https://www.htmlwidgets.org/), so you can embed a full
genome browser in an **R Markdown** document, a **Shiny** app, or
straight from the **R console**.

The API is JBrowse’s own: `JBrowseR()` takes the options of JBrowse’s
`createLinearGenomeView`, and `JBrowseRApp()` those of `createApp`, as
named arguments under JBrowse’s names. Assemblies, tracks and sessions
are the same [JSON objects](https://jbrowse.org/jb2/docs/config_guide/)
a `config.json` holds, written as R lists, so an option, track type or
view type JBrowse gains needs nothing added to the package.

``` r
library(JBrowseR)

# an entire human genome browser in one line — assembly, reference name
# aliases, cytobands, and gene-name search all included
JBrowseR(assembly = "hg38", location = "BRCA1")

# a whole options object kept in JSON
do.call(JBrowseR, jsonlite::read_json("options.json"))
```

## Installation

Install from CRAN, or from [GitHub](https://github.com/GMOD/JBrowseR). The
GitHub version tracks the latest JBrowse releases, which a daily job rebundles.

``` r
install.packages("JBrowseR")

# install.packages("pak")
pak::pak("GMOD/JBrowseR")
```

## Quick tour

Point at a hub genome by name and add tracks by URL — the track type and
its index files are inferred automatically.

``` r
JBrowseR(
  assembly = "hg38",
  tracks = list(
    list(
    uri =
      "https://jbrowse.org/genomes/GRCh38/alignments/NA12878/NA12878.alt_bwamem_GRCh38DH.20150826.CEU.exome.cram",
      name = "NA12878 Exome"
    )
  ),
  location = "17:43,044,295..43,048,000"
)
```

<img src="man/figures/demo-alignments.png" width="100%" />

View results you computed in R directly on the genome — no files, no web
server:

``` r
peaks <- data.frame(
  chrom = "17",
  start = seq(43000000, 43120000, by = 12000),
  end   = seq(43000000, 43120000, by = 12000) + 4000,
  name  = paste0("peak", 1:11),
  score = round(runif(11, 5, 100))
)

JBrowseR(
  assembly = "hg38",
  tracks = list(track_data_frame(peaks, "R_peaks")),
  location = "17:43,000,000..43,125,000"
)
```

<img src="man/figures/demo-dataframe.png" width="100%" />

A `displays` entry plots the columns the way a grammar of graphics does:
a `LinearMarkDisplay` maps a column to the value axis and another to a
colour scale, and the axis, legend and reference lines follow from the
scales. This is a windowed Fst scan between two *Drosophila*
populations, computed in R:

``` r
JBrowseR(
  assembly = "dm6",
  tracks = list(track_data_frame(
    fst, "Fst (African vs cosmopolitan)",
    displays = list(list(
      type = "LinearMarkDisplay",
      encoding = list(
        y = list(axis = list(title = "Fst"), rules = list(list(value = 0.25)))
      ),
      marks = list(list(
        mark = "bar",
        encoding = list(
          y = "fst",
          color = list(
            field = "fst",
            scale = list(
              type = "threshold",
              domain = list(0.12, 0.25),
              range = list("#90a4ae", "#f9a825", "#d84315")
            )
          )
        )
      ))
    ))
  )),
  location = "chr2R:11,900,000..12,450,000"
)
```

<img src="man/figures/demo-marks.png" width="100%" />

Files on your own machine need no host either — `local_files` reads them
into the document, and a track refers to one by name as if it were a
URL. The sibling index comes along, so an indexed file stays indexed and
only the region on screen is ever read:

``` r
JBrowseR(
  assembly = "hg38",
  tracks = list(list(uri = "peaks.bed.gz", name = "Peaks")),
  local_files = "~/data/peaks.bed.gz",
  location = "17:43,000,000..43,125,000"
)
```

A track’s *display* can plot its data — a `GWASTrack` with a
`LinearManhattanDisplay` draws genome-wide summary statistics as a
Manhattan plot in the linear view, no separate plotting widget needed:

<img src="man/figures/demo-manhattan.png" width="100%" />

Compare whole genomes with `JBrowseRApp()` — several assemblies stacked,
the blocks each pair shares drawn between the rows (here four *E. coli*
strains tied by one all-vs-all alignment), or the same alignment as a
whole-genome dotplot. See the [comparative
synteny](https://gmod.github.io/JBrowseR/articles/comparative-synteny.html)
vignette, or run it on Colab: [![Open In
Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/GMOD/JBrowseR/blob/main/examples/JBrowseR_comparative_colab.ipynb)

<img src="man/figures/demo-synteny.png" width="100%" />

<img src="man/figures/demo-dotplot.png" width="100%" />

## Try it live

The figures above are screenshots so the package stays small, but the
website hosts the same browsers as **real, interactive widgets** — pan,
zoom, and click features in the page:

- [Live embedded
  browsers](https://gmod.github.io/JBrowseR/articles/live-browser.html)
  — a hub genome, a custom FASTA, an R data frame as a track, and a GWAS
  Manhattan plot
- [Comparing genomes,
  live](https://gmod.github.io/JBrowseR/articles/synteny.html) — a
  linear synteny view and a dotplot

For the Shiny side, [**JBrowseR
demos**](https://jbrowse.shinyapps.io/demos/) is every [example
app](examples/README.md#shiny-apps) in one place — gene search, a data
frame as a track, a slider that re-runs the analysis, SKBR3 structural
variants, a browser kept in a JSON file, and a plugin.

## Getting started

See the vignettes:

- [Introduction](https://gmod.github.io/JBrowseR/articles/JBrowseR.html)
  — the declarative API and a gallery of demos
- [Custom browser
  tutorial](https://gmod.github.io/JBrowseR/articles/custom-browser-tutorial.html)
  — build a browser for your own assembly and data
- [Hosting
  data](https://gmod.github.io/JBrowseR/articles/creating-urls.html) —
  CORS + range-request requirements, and viewing local files
- [A browser in a JSON
  file](https://gmod.github.io/JBrowseR/articles/json-tutorial.html) —
  options kept in JSON

## Citation

If you use JBrowseR in your research, please cite:

[Hershberg et al., 2021. JBrowseR: An R Interface to the JBrowse 2
Genome Browser](https://doi.org/10.1093/bioinformatics/btab459)

    @article{hershberg2021jbrowser,
      title={JBrowseR: An R Interface to the JBrowse 2 Genome Browser},
      author={Hershberg, Elliot A and Stevens, Garrett and Diesh, Colin and Xie, Peter and De Jesus Martinez, Teresa and Buels, Robert and Stein, Lincoln and Holmes, Ian},
      journal={Bioinformatics}
    }

## For developers

The R package ships a prebuilt JavaScript bundle in `inst/htmlwidgets/`,
built from the `@jbrowse` releases `package.json` pins. To rebuild it,
install [pnpm](https://pnpm.io) and run:

    git clone https://github.com/GMOD/JBrowseR
    cd JBrowseR
    pnpm install
    pnpm build       # writes inst/htmlwidgets/JBrowseR.js and .css
    R -e 'devtools::install()'
