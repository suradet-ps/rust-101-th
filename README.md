# rust-101-th

```
██████╗ ██╗   ██╗ ██████╗████████╗         ██╗ ██████╗ ██╗
██╔══██╗██║   ██║██╔════╝╚══██╔══╝         ██║██╔═══██╗██║
██████╔╝██║   ██║███████╗   ██║   █████╗   ██║██║   ██║██║
██╔══██╗██║   ██║╚════██║   ██║   ╚════╝   ██║██║   ██║██║
██║  ██║╚██████╔╝██████╔╝   ██║            ██║╚██████╔╝██║
╚═╝  ╚═╝ ╚═════╝ ╚═════╝    ╚═╝            ╚═╝ ╚═════╝ ╚═╝
```

---

## ◆ PULSE

[![GitHub Pages](https://img.shields.io/badge/Pages-live-2ea44f)](https://suradet-ps.github.io/rust-101-th/)
[![License](https://img.shields.io/badge/license-CC%20BY--SA%204.0-blue.svg)](#-anatomy)

Rust has a first ownership, and a first tutorial - rust-101-th is the
Thai bridge to that exact moment. This is the complete Thai translation
of the `Rust-101` tutorial: 17 parts built with mdbook, terminology
locked by a single glossary, and every code block byte-identical to the
original (only the comments inside code are translated). The links are
checked against the built book (161 anchors), the structure mirrors the
upstream repo part-for-part, and the license travels with the text.
Built for the Thai-speaking student of Rust:
[suradet-ps.github.io/rust-101-th](https://suradet-ps.github.io/rust-101-th/).

| แปลครบ 17 บท ▣ | Glossary ▣ | ลิงก์ 161/161 ▣ | Build ผ่าน ▣ |
|---|---|---|---|

*v1.0.0 - translation, glossary, verification, and the static build
are all sealed.*

> Built with mdbook 0.5 + Markdown, translated from
> [RalfJung/rust-101](https://github.com/RalfJung/rust-101), verified by
> script and rendered as static HTML - a tutorial with the pages on the
> page.
>
> **suradet-ps**, artifact keeper

---

## ◆ IGNITION

One runtime, three commands.

```
⟫ git clone https://github.com/suradet-ps/rust-101-th.git
⟫ cd rust-101-th
⟫ cargo install mdbook
⟫ mdbook serve --open
```

Open [http://localhost:3000](http://localhost:3000).

```
⟫ mdbook build                                   # static HTML into book/
⟫ powershell scripts/check-links.ps1             # all anchors in the built book (pwsh on Linux/macOS)
⟫ powershell scripts/verify-translation.ps1      # byte-exact check vs the raw-source baseline
```

> On Linux or macOS, run the verification scripts using `pwsh scripts/<script>.ps1`.
> `verify-translation.ps1` checks against `raw-source/` (the English
> baseline shipped in this repo) or via `-Orig <path>`.

<details>
<summary>Translating a chapter</summary>

A chapter is a file: `src/<chapter>.md`, listed in `src/SUMMARY.md`.
The glossary lives in `GLOSSARY.md` - a term is chosen once and reused
everywhere. Code blocks keep every statement, identifier, and string
literal verbatim; only the comments inside code and the prose are
translated - in the original, the comments are the tutorial.
Heading anchors follow mdbook's slug rules (Thai tone marks are
stripped), so anchors are copied from the built HTML, never guessed.
One deviation from upstream is intentional and documented: the upstream
`part10` exercise links to `part05.html#section-6`, a pycco-generated
target that does not exist in the mdbook build - the Thai edition fixes
the target to `part05-clone.html#ตัวเลขขนาดใหญ-big-numbers` so every
link resolves. The code itself is byte-identical to the upstream
`RalfJung/rust-101` sources with two intentional renderings: exercise
lines that upstream marks `/*@@*/` appear as `unimplemented!()` (the
official workspace form), and the C++ examples that upstream keeps in
block comments are shown as `cpp` code blocks (parts 04 and 06).

</details>

---

## ◆ ANATOMY

One stack, zero custom JS, several quiet helpers.

- **Translates** - the complete tutorial: welcome, introduction (parts
  00-03), basic Rust (parts 04-10), and advanced Rust (parts 11-16) -
  Thai prose over untouched code.
- **Glossaries** - `GLOSSARY.md` locks the vocabulary (ownership =
  ความเป็นเจ้าของ, borrowing = การยืม, lifetime = อายุขัย), so part
  sixteen agrees with part four.
- **Verifies** - `scripts/verify-translation.ps1` diffs every code
  block (comments stripped), heading level, and link target against
  `raw-source/` - the English baseline converted from upstream
  `RalfJung/rust-101` - byte-exact or it does not pass. The baseline
  is generated from the upstream `src/partXX.rs` files; the book's
  code is byte-identical to upstream (see the notes below).
- **Checks** - `scripts/check-links.ps1` walks the built book and
  resolves every anchor link against real heading ids - 161 of them,
  all reachable.
- **Builds** - mdbook renders static HTML into `book/`, zero server
  runtime, readable offline and searchable by built-in static index.
- **Licenses** - CC BY-SA 4.0, inherited from upstream, with the
  LICENSE file shipped beside the text.

---

## ◆ RITUALS

**The core ceremony** - the translation pass:

1. Open a chapter in `src/`. The English baseline sits in
   `raw-source/` (converted from upstream `RalfJung/rust-101`'s
   `src/partXX.rs` files) - structure is a contract.
2. Translate the prose and the code comments; keep every statement,
   identifier, and string literal as the original wrote it.
3. Consult `GLOSSARY.md` for every term that already has a canon. New
   terms get proposed in the glossary first.
4. Build, verify, check. The book builds clean, the diff is byte-exact,
   and the anchors resolve.

**The ceremony of the anchor** - mdbook slugs strip Thai tone marks
from Thai headings. Anchors are read from the built HTML, written into
the source, and re-verified - a guessed anchor is a broken link waiting
to happen.

**The ceremony of the code block** - in the original, the comments ARE
the tutorial, so a translated comment is not a regression - but a
translated identifier, string literal, or statement is. The verifier
strips comments and compares the rest byte-for-byte; the verifier is
the conscience of the repo.

---

## ◆ ECHOES

**Where this artifact is heading**

```
P1 ▸ SUMMARY + welcome, introduction (parts 00-03) ───────────────────── ▸ sealed
P2 ▸ basic Rust (parts 04-10) ────────────────────────────────────────── ▸ sealed
P3 ▸ advanced Rust (parts 11-16) ─────────────────────────────────────── ▸ sealed
P4 ▸ glossary, license, link verification, mdbook build, CI deploy ───── ▸ sealed
```

**Raising the artifact** - the honest path lives in `GLOSSARY.md`
(term canon), `scripts/` (the verification gate), and `book.toml`
(book config). New chapters follow the frontmatter-free contract of
the SUMMARY. Open an issue first to discuss a change.

**Status** - on every change: `mdbook build` must pass, the
translation verifier must report byte-exact code across all 17
chapters, and the link checker must report `ALL ANCHOR LINKS OK`.
[Watch the gates](scripts).

---

```
  ─────────────────────────────────────────
   Rust มี ownership ครั้งแรกของมัน
   ทุกหนังสือมีหน้าแรกของมัน
  ─────────────────────────────────────────
```

Translated from the [Rust-101](https://github.com/RalfJung/rust-101)
tutorial by [Ralf Jung](https://github.com/RalfJung), which is licensed
under [CC BY-SA 4.0](LICENSE).