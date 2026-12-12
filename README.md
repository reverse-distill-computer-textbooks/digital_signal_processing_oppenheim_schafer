# Digital Signal Processing: study guide

Independent companion to Alan V. Oppenheim and Ronald W. Schafer, *Digital Signal Processing*, Prentice-Hall, 1975, ISBN 9780132146357. The [library record](https://opsv-fit.lib.fit.ac.jp/en/recordID/catalog.bib/BA00027394) and the [first-print copyright page preserved in a USPTO exhibit](https://ptacts.uspto.gov/ptacts/public-informations/petitions/1459644/download-documents?artifactId=qauorbWthTLA1Sp44xdK767h44g8WGw-drmZ4BMHJ4vTQ7TmU7gD33s#page=2) identify the edition. The guide maps the [printed contents](https://www.scribd.com/document/783031615/Alan-v-Oppenheim-Ronald-W-Schafer-Digital-Signal-Processing-1975-Prentice-Hall-Libgen-li) (unnumbered introduction, eleven chapters, 80 numbered contents entries). This is not *Discrete-Time Signal Processing* (1989). [MIT OpenCourseWare’s reading map](https://www.ocw.mit.edu/courses/res-6-008-digital-signal-processing-spring-2011/pages/readings/) is a supplementary resource. All study notes, worked problems, diagrams and source files here are original; the [license](LICENSE) does not cover the book.

Start with [the study map and labs](start.md) or the [chapter index](CHAPTERS.md).

## Read locally

```sh
python3 -m http.server 8000
```

Open http://localhost:8000/. The searchable reader and chapter index use the same manifest. The reader uses pinned CDN scripts. The [GitHub Pages address](https://reverse-distill-computer-textbooks.github.io/digital_signal_processing_oppenheim_schafer/) is canonical if deployed; this repository does not enable Pages.

## Run and verify

```sh
python3 examples/python/dsp_lab.py
python3 -m unittest discover -s tests -v
rustc --edition=2021 examples/rust/dsp_lab.rs -o /tmp/dsp-lab
/tmp/dsp-lab
rustc --edition=2021 --test examples/rust/dsp_lab.rs -o /tmp/dsp-lab-test
/tmp/dsp-lab-test
iverilog -g2012 -s tb_fir3 -o /tmp/dsp-fir examples/systemverilog/fir3.sv examples/systemverilog/tb_fir3.sv
vvp /tmp/dsp-fir
```

The Goertzel lab compares complex values, not just magnitudes, against the direct finite DFT. The RTL lab compares two fixed-point output policies against an integer scoreboard. These are bounded numerical and simulation checks, not claims about FPGA clock speed, synthesis, or formal equivalence.
