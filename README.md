# nix-latex-template

A LaTeX document built reproducibly with Nix: latexmk and TeX Live from
nixpkgs, and the shared hooks from
[nix-hooks](https://github.com/amatos/nix-hooks).

## Start a document

```sh
mkdir my-paper && cd my-paper
nix flake init -t github:amatos/nix-latex-template
git init && git add -A
```

## Build

```sh
nix build          # result/main.pdf
nix flake check    # builds the PDF and runs every hook
```

The PDF's embedded dates come from the last commit, so the same commit
builds the same PDF.

## Write

```sh
nix develop        # TeX Live, latexmk, and the hooks in .git/hooks
latexmk -pvc main.tex   # rebuilds build/main.pdf on every save
```

With direnv, `direnv allow` enters the shell on `cd`.

## Customize

| What | Where |
| --- | --- |
| CTAN packages | `texliveFor` in [flake.nix](flake.nix), e.g. `ps.biblatex ps.biber` |
| Entry point | `document` in [flake.nix](flake.nix) |
| Engine (pdflatex, lualatex, xelatex) | `$pdf_mode` in [.latexmkrc](.latexmkrc) |

`texliveSmall` covers most articles. When a package is missing, the build
fails with `File 'foo.sty' not found`: add `ps.foo` to `texliveFor`, or switch
to `texliveMedium` or `texliveFull`.
