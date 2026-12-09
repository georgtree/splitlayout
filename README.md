# splitlayout - Dynamic pane layouts for Tcl/Tk

[![Tests: Linux, Windows UCRT64 and MSVC](https://img.shields.io/github/actions/workflow/status/georgtree/splitlayout/tests.yml?branch=main&label=Tests%3A%20Linux%2C%20Windows%20UCRT64%20and%20MSVC)](https://github.com/georgtree/splitlayout/actions/workflows/tests.yml)

`splitlayout` is a pure Tcl megawidget for creating dynamically resizable layouts from nested `ttk::panedwindow`
widgets. Split a content area, add panes beside existing ones, remove subtrees, or exchange content between panes
without recreating the surviving application widgets.

## What it gives you (at a glance)

- Horizontal and vertical splits, combined at any nesting depth.
- Two or more panes in each split, with ordered insertion of new siblings.
- Retention of existing content when a leaf is split.
- Removal of individual panes or complete subtrees, with automatic collapse of redundant parent splits.
- Content swapping between leaves at different nesting levels.
- Leaf moves to edge or sibling destinations, preserving application widgets and state.
- Optional rectangular headers for mouse-driven swaps, edge moves, and insertion at sashes.
- Relative pane proportions and interactive sash resizing.
- Live resizing or deferred resizing with a configurable sash preview.
- Inspection of both the logical layout tree and the actual Tk widget hierarchy.
- Undocking owned content into native windows and docking it back without recreating widgets.
- Notebook pages with independent layout trees, tab reordering and scrollable tab strips.
- Hidden panes that retain their widgets and can return to their former location.
- Layout snapshots for restoring page order, pane placement and floating windows.
- Virtual events and button callbacks for integrating application actions.

Start with the [two-pane example](https://georgtree.github.io/splitlayout/splitlayout-splitlayout.html#quick-start).

## General concept

By default a layout starts with one empty **leaf**. Each leaf owns a content frame into which the application places its widgets.
Splitting a leaf converts its node into a **split** and creates two new leaf nodes. A split owns a panedwindow and
has an ordered list of children. Each child can itself be a leaf or another split.

A split can contain more than two children. Use `insert` to add an empty leaf beside an existing child without
introducing another nesting level.

Layouts must be expressible through successive horizontal or vertical subdivisions. A pane can occupy the full
height or width beside a more deeply subdivided region, producing arrangements similar to row or column spans.
There are no grid coordinates or `-rowspan`/`-columnspan` options, and arbitrary overlapping grid arrangements are
not supported.

### Two hierarchies

The **logical tree** describes pane order, split orientation, and geometry relationships. The **Tk widget tree**
describes actual widget ownership and pathnames.

All managed content frames, optional leaf and split wrappers, and split panedwindows are immediate Tk children of the
layout hull.  Grip canvases are children of their wrappers. Application widgets are descendants of their content
frame. Splitting, promoting, or swapping content changes its logical placement and geometry container, while its actual
Tk parent and widget pathnames stay the same.

Removing a content frame destroys that frame and its application widgets. Destroying the layout destroys all its
content, including floating windows. Surviving frames retain their widgets and state.

## Requirements

- Tcl and Tk 9.0 or newer.
- [argparse](https://github.com/georgtree/argparse), and Tcllib’s `textutil::adjust` module, used by argparse for help formatting.

## Continuous integration

Pushes run the GUI suite with Tcl/Tk 9.1.0, argparse and tklib tooltip on Linux GCC (Xvfb), Windows UCRT64 and
Windows MSVC. **Actions → Build packages → Run workflow** tests all three installations and publishes the archives
and SHA-256 checksums to the moving `latest` release. Each archive contains the pure Tcl package and its manuals.

## Installing

From the source directory, run:

```sh
./configure
make
make test
sudo make install
```

Use `make install` without `sudo` when installing into a user-writable prefix. On Windows, run the commands in an
MSYS2 shell with your Tcl/Tk installation available through the environment.

From a Visual Studio developer command prompt, enter `win` and run the following with your Tcl/Tk 9 installation.
Make argparse, Tcllib and, for tooltip tests, tklib tooltip available through Tcl's package search path.

```bat
nmake /f makefile.vc INSTALLDIR=C:\Tcl
nmake /f makefile.vc INSTALLDIR=C:\Tcl test
nmake /f makefile.vc INSTALLDIR=C:\Tcl install
nmake /f makefile.vc INSTALLDIR=C:\Tcl dist-zip
```

Use `TCLSH=...` to select a different Tcl executable, or `uninstall` to remove the installed package and manuals.

To select a Tcl installation and a custom installation prefix:

```sh
./configure \
    --with-tcl=/path/to/tcl/lib \
    --prefix=/your/prefix \
    --exec-prefix=/your/prefix
make
make test
make install
```

`--with-tcl` takes the directory containing `tclConfig.sh`. Use matching Tcl/Tk installations and make argparse
available to the selected interpreter. Tests require a graphical display.

Installation follows the configured prefix: the Tcl source and `pkgIndex.tcl` go together in
`lib/splitlayout0.1`. Load the installed package with:

```tcl
package require splitlayout 0.1
```

For a nonstandard prefix, add its library directory to Tcl's search path before loading the package:

```tcl
lappend auto_path /your/prefix/lib
package require splitlayout 0.1
```

Windows Tcl paths can use forward slashes. The same search-path mechanism can be used to locate argparse.

To stage an installation without writing into the configured system prefix:

```sh
make install DESTDIR=/path/to/staging
```

To uninstall, keep the configured build directory and use the same installation directory overrides:

```sh
sudo make uninstall
```

Omit `sudo` for a user-writable prefix. For a staged installation, use `make uninstall DESTDIR=/path/to/staging`.

## Documentation

The generated HTML documentation is available online:

- [Documentation home](https://georgtree.github.io/splitlayout/)

The repository also includes generated HTML under `docs/` and manual pages as `docs/*.n`. Open `docs/index.html` to
browse the local HTML documentation.
