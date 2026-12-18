![MegaconvertGS title screen](docs/screens/title.png)

# MegaconvertGS

An image converter for the Apple IIgs, written from scratch in 65816 assembly for GS/OS.
It opens pictures from the Apple II and IIgs, the Atari ST, the Amiga, the Commodore 64,
the Macintosh, the PC, Unix machines, the Amstrad CPC, the Atari 8-bit, the MSX, the ZX
Spectrum and today's computers (PNG, JPEG, GIF, BMP, TIFF), remaps them to Super Hi-Res
in 320 or 640 mode or with a palette for every line, and saves them in IIgs and modern
formats.

MegaconvertGS is a successor to SuperConvert, the IIgs image converter by Jason Harper
and Ian Brumby, and follows its windows, menus and conversions. Where GS Remap (a modern
reimplementation of SuperConvert's conversions) has a function, MegaconvertGS gives the
same result pixel for pixel.

**[Read the user manual (PDF)](docs/MegaconvertGS-Manual.pdf)**: a guided tour, every menu and window, and a
reference of all load and save formats, with colour screenshots.

## Features

- **Nearly 70 load formats** from fourteen computer types, chosen in the Load formats window or
  recognised by File > Open from the file's type, size or contents.
- **Remap** true colour pictures to the screen: 320 x 200 in 16 colours, 640 x 200 in 4,
  640 dither mode, or multipalette (up to 16 palettes, or a palette for every line: 3200
  colours, saved as "3200 color", DreamGrafix or Apple Preferred, and shown with all 200
  palettes in View full screen); a calculated, default,
  grey, stored or other palette; closest match, pattern dither or error diffusion; any
  size in scale steps, with Quick remap for a preview.
- **The True color menu:** histogram equalization, median, sigma, emboss, blur, sharpen,
  solarize, find edges, more or less contrast, rotate and flip, and image info with
  colour histograms.
- **Monochrome images:** error diffusion, pattern dither, threshold or halftone, and back
  to a screen or true colour picture with a choice of aspect, scaling and shrinking.
- **The image window:** the screen, true colour or monochrome image at four zooms, with
  selections, crop, pixel peek, copy to the Clipboard and full screen, half size and X4
  views.
- **Load & convert:** many files or whole folders at once, loaded one after another, and
  saved automatically if you like.
- **Save** as Apple Preferred, $C1, PackBytes, PaintWorks, Finder icons, icon resources,
  a desktop background INIT (★ also made from any picture in one step, in the desktop's
  standard 640 colours), hex data, GIF, PNG, TIFF and BMP, as Apple II HiRes,
  Double HiRes, LoRes and Double LoRes screens, and as Print Shop graphics (Apple II
  black & white and IIgs colour) and ★ Print Shop IIgs full panels.
- **Extras:** Oscilloscope Art, Examine file (hex, text and histogram), the System info
  report, font lists and key chart, Preferences, and help for every menu item.

## Screenshots

| | |
|---|---|
| ![Load formats and Save formats](docs/screens/main.png) | ![The Remap dialog](docs/screens/remap.png) |
| The Load formats and Save formats windows, with the Macintosh formats | The Remap dialog: mode, palette, rendering and size |
| ![The image window](docs/screens/image-window.png) | ![The macaw remapped, on the full screen](docs/screens/remapped.png) |
| A picture in the image window, drawn in the desktop's colors | The result on the full screen: 320 mode, calculated palette |

Macaw photo by Kaitlin Dowis on Unsplash.

## Examples

Photos put through MegaconvertGS 1.6.1 in the emulator: each scaled to 320 x 200, then
remapped, filtered or made monochrome. `docs/screens/make_examples.sh` makes them, from
any photos.

| | | | |
|---|---|---|---|
| ![A macaw, the original photo](docs/screens/examples/macaw.png) | ![The macaw in 320 mode](docs/screens/examples/macaw-320.png) | ![The macaw in 640 dither mode](docs/screens/examples/macaw-640-dither.png) | ![The macaw in multipalette](docs/screens/examples/macaw-multipalette.png) |
| The original photo | Remapped to 320 mode | Remapped to 640 dither mode | Remapped to multipalette |
| ![Nyhavn harbour, the original photo](docs/screens/examples/harbour.png) | ![Nyhavn in greys, error diffusion](docs/screens/examples/harbour-greys-diffusion.png) | ![Nyhavn in black and white, error diffusion](docs/screens/examples/harbour-mono-diffusion.png) | ![Nyhavn in black and white, halftone](docs/screens/examples/harbour-halftone.png) |
| The original photo | Greys, error diffusion | Monochrome, error diffusion | Monochrome, halftone |
| ![Houses on Burano, the original photo](docs/screens/examples/burano.png) | ![Burano embossed](docs/screens/examples/burano-emboss.png) | ![Burano's edges](docs/screens/examples/burano-find-edges.png) | ![Burano solarized](docs/screens/examples/burano-solarize.png) |
| The original photo | Emboss | Find edges | Solarize |

Photos from Unsplash: macaw by Kaitlin Dowis, Nyhavn by LePei Visual, Burano by Katy Cao.

## Load formats

New in MegaconvertGS (not in SuperConvert) are marked with ★.

| Computer | Formats |
|---|---|
| Apple II | HiRes and Double HiRes (colour or black & white; ★ packed, type $08; ★ LZ4FH-packed HiRes; ★ Double HiRes as NAME.BIN + NAME.AUX pairs, Dazzle Draw / A2FC and A2FM files and bmp2dhr's .DHR pieces), ★ LoRes and Double LoRes, Print Shop graphics, ThunderScan scans, Works of Art pages (Springboard Publisher), TDM 40 and 80 column text screens |
| Apple IIgs | Super Hi-Res ($C0 PackBytes and Apple Preferred, ★ whole when larger than a screen, ★ with every line's palette when it has 3200 colours, $C1), PaintWorks and Paintworks Gold, DreamGrafix (256 and 3200 colours), Print Shop IIgs colour graphics and library, ★ Print Shop IIgs full panels (440 x 364, $F8/$C324), Finder icons, AST and ComputerEyes digitizer files, "3200 color" pictures (plain, .3201 and compressed) |
| Atari ST | Degas, Degas Elite, Neochrome, Tiny, Spectrum 512 (plain and compressed) |
| Amiga | IFF ILBM (with HAM, Extra HalfBrite and 24-bit) |
| Commodore 64/128 | Doodle, Koala, Print Shop screens (and other 8002-byte hires bitmaps), ★ Art Studio (and Interpaint and other 9002-byte hires pictures), ★ Advanced Art Studio, ★ FLI Graph, ★ Amica Paint |
| Macintosh | MacPaint (three ways), ScreenMaker, ★ QuickDraw PICT (version 1 and 2, 1 to 32 bits) |
| PC | BMP (1 to 32 bits, Windows and OS/2), GEM/Ventura IMG, PC Paintbrush, DeluxePaint LBM, FliAway frames |
| Unix | Sun Rasterfile, SGI, PBM/PGM/PPM |
| ★ Amstrad CPC | Screens (.SCR, with or without the AMSDOS header, or packed by OCP Art Studio) in mode 0, 1 or 2, with the colours and mode of the .PAL file beside them |
| ★ Atari 8-bit | MicroPainter (.MIC), Graphics 8 and Graphics 9 screens |
| ★ MSX | Screen 2 (MSX1, 256 x 192), Screen 5, 7 and 8 (MSX2, 256 or 512 x 212, with the file's palette): BSAVE files |
| ★ ZX Spectrum | Screen (.SCR, 6912 bytes, or 6144 without colours) |
| Any computer | JPEG (baseline and ★ progressive), GIF (87a, 89a, interlaced, transparent), PNG (every kind), CompuServe RLE, IPI, QRT, ★ TIFF, ★ Truevision Targa (TGA) |

A picture larger than the screen is fitted to it; black & white pictures taller than a
screen become true colour pictures. Pictures with a palette for every line ("3200 color",
DreamGrafix 3200, Apple Preferred with MULTIPAL) load with all 200 palettes, shown in View
full screen. SuperConvert's New Print Shop graphics entry is left
out: SuperConvert never loaded it, and its Apple II files are not described anywhere.

**Babelfish.** With [Babelfish](https://speccie.uk/software/babelfish) installed (Seven
Hills Software's freeware file translators), the External (Babelfish™) entries import
through Babelfish's own Open dialog: True Color Import makes a true colour picture, and
PixelMap Import a screen image (or a true colour picture, when the map is larger than the
screen). Its translators read Apple Preferred, Super Hi-Res screens, MacPaint, Print Shop
and Print Shop GS, GEM/IMG, PBM/PGM/PPM, ComputerEyes, Visionary, ThunderScan, Works of
Art, Single and Double Hi-Res, and anything else written for it later.

## Save formats

Apple Preferred ($C0/2), uncompressed screen ($C1), PackBytes ($C0/1), PaintWorks ($C0/0),
★ "3200 color" pictures ($C1/2, each line's colour table), ★ DreamGrafix ($C0/8005, LZW, 256 colours),
Finder icon (a new file, or added to one), icon resource (★ a new file, or added to one),
desktop background image INIT (★ or Desktop background INIT, standard colors: any picture fitted
to 640 x 200 and dithered in the standard 640 mode colours the Finder uses, each column of two with
its own four, so the desktop's menus, windows and icons keep their colours), hex data, GIF, PNG
(with compression and comment options),
TIFF (with SuperConvert's TIFF Save Options), ★ BMP, ★ Apple II HiRes and Double HiRes
(colour or black & white, plain or ★ packed), ★ Apple II LoRes and Double LoRes, ★ Print Shop
graphics (Apple II black & white, IIgs colour, ★ IIgs full panels), and pictures for other computers: ★ Atari ST
Degas Elite (.PC1 in 320 mode, .PC2 in 640 mode with four colours), ★ Amstrad CPC Mode 0 and
Mode 1 screens (.SCR, half the width, with an OCP Art Studio .PAL file beside it for the
colours), ★ MSX2 Screen 7 (512 x 212, 16 colours) and Screen 8 (256 x 212, the fixed 256
colours), ★ MacPaint (fitted to the page and dithered in black & white), ★ PC Paintbrush (.PCX,
every pixel and colour as it is) and ★ Portable Pixmap (.PPM). GIF, PNG, TIFF, BMP and PPM
are written with square pixels, as the picture looks. The Apple II screens are fitted to
280 x 192 (Double HiRes: 140 x 192 colour pixels or 560 x 192 dots; LoRes: 40 x 48
blocks; Double LoRes: 80 x 48) and dithered in the Apple II colours; HiRes colour works
in dot pairs and picks each byte's colour pair. ★ Apple II save options choose the
dithering (error diffusion, a 4 x 4 pattern, or none) and whether the picture fills the
screen or keeps its proportions, centred on black. A picture already in Apple II colours
(Remap's Other palettes have them) keeps them exactly. The packed ones are Apple's own:
type $08 (FOT), aux type $4000 or $4001, packed with PackBytes. Print Shop graphics are
fitted to 88 x 52 dots on white paper and dithered with the same options: the Apple II
graphic in black and white (type $06, aux type $5800, 576 bytes, as Print Shop writes it;
copy it to a DOS 3.3 disk for Print Shop), the IIgs graphic in its eight colours (type
$F8, aux type $C323, 1716 bytes, as on Print Shop IIgs's own disks). A ★ Print Shop IIgs full
panel is made the same way at 440 x 364 dots (type $F8, aux type $C324), packed as Print Shop
IIgs packs its own. With Babelfish installed,
its exports write the screen image (PixelMap Export: Apple Preferred, Super Hi-Res,
MacPaint or Print Shop) or the true colour picture (True Color Export: a raw PPM)
through Babelfish's Export dialog.

## Speed

MegaconvertGS has been made several times faster than its first versions without
changing a single result: every picture still matches GS Remap's. Times in MAME at the
IIgs's 2.8 MHz:

| Task | Before | Now | Faster |
|---|---:|---:|---:|
| The remap test suite (43 remaps) | 1585 s | 387 s | 4.1x |
| Remap a 640 mode screen to 320 mode | 95.5 s | 10.9 s | 8.8x |
| Remap a 320 x 200 picture to 640 mode | 54.4 s | 9.9 s | 5.5x |
| Remap a picture to multipalette | 46.5 s | 15.6 s | 3.0x |
| Open the 22 test PNGs | 463 s | 227 s | 2.0x |
| Open a 700 x 500 PNG | 177 s | 64 s | 2.8x |
| Open a 320 x 200 JPEG (quality 90) | 41.0 s | 18.1 s | 2.3x |
| Open a 640 x 480 JPEG photograph | 127.3 s | 73.9 s | 1.7x |
| Remap a 700 x 500 picture (fitted, 320 mode) | 26.7 s | 16.4 s | 1.6x |
| Save as PNG | 62.0 s | 27.6 s | 2.2x |
| Save as GIF | 41.8 s | 25.6 s | 1.6x |
| Save as TIFF | 32.5 s | 17.9 s | 1.8x |
| Monochrome, error diffusion | 29.8 s | 13.8 s | 2.2x |
| Monochrome image back to a screen | 75.3 s | 19.8 s | 3.8x |
| Histogram equalization | 12.9 s | 10.6 s | 1.2x |
| More or less contrast | 7.8 s | 5.4 s | 1.4x |
| Median filter | 30.3 s | 18.4 s | 1.6x |
| Blur | 19.6 s | 13.9 s | 1.4x |
| Sigma filter | 16.0 s | 10.1 s | 1.6x |

How it was done: [docs/speed-plan.md](docs/speed-plan.md).

## Download and run

Download **MegaconvertGS.po** from the
[Releases](https://github.com/portwally/MegaconvertGS/releases) page: an 800K ProDOS disk
with three files and the program's Finder icon:

- **MegaconvertGS:** the program (GS/OS type S16)
- **MCGS.Help:** the help text, for Help! and Menu item help
- **MCGS.Title:** the title picture shown at start-up (a click or a key skips it; without
  the file there is none)
- **Icons/MCGS.Icons:** the Finder icon (the Finder reads icon files from a disk's Icons
  folder; on a hard disk, copy it into the Icons folder there)

**You need** an Apple IIgs with GS/OS (it is tested with System 6.0.4) and enough memory
for the pictures you open; it is tested in MAME with 4 MB. The disk doesn't start by
itself: boot your System 6 disk or hard disk, then open the MegaconvertGS disk in the
Finder and double-click MegaconvertGS. To keep it on a hard disk, copy the three files
into one folder. Preferences are saved in MCGS.Prefs beside them.

- **On a real IIgs:** write the image to a 3.5" disk, or use it with a FloppyEmu, BlueSCSI
  or similar device.
- **In MAME** (on a Mac, easiest through [Ample](https://github.com/ksherlock/ample)):
  choose the Apple IIgs, boot your System 6 hard disk image, and put MegaconvertGS.po in a
  3.5" drive.

To build it yourself, see [docs/BUILDING.md](docs/BUILDING.md).

## Credits

- MegaconvertGS: © 2026 Walter Tengler
- A successor to SuperConvert by Jason Harper and Ian Brumby, published with the kind
  permission of Ian Brumby. Its code is new, written from scratch.
- The Apple II character set is drawn from the Print Char 21 font by Kreative Software.
- Built with Merlin 32 and Cadius, tested in MAME (through Ample) against GS Remap.

## For developers

- [Building and testing](docs/BUILDING.md): the tools, building, running it in MAME, and
  the test suites.
- [How it works](docs/TECHNICAL.md): the source layout and segments, how each part
  matches SuperConvert and GS Remap, and the history of the milestones.
- [Speed plan](docs/speed-plan.md) and SuperConvert as read from its program file
  (`docs/superconvert-*.md`).
