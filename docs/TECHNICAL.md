# How MegaconvertGS works

MegaconvertGS is a GS/OS desktop application (type S16) written in 65816 assembly for
Merlin 32. Its code is new; what it follows is SuperConvert 4: its windows, lists, menus,
dialogs and conversions, as read from its program file and documentation (the
`superconvert-*.md` files in this folder). Where GS Remap, a modern reimplementation of
SuperConvert's conversions, has a function, MegaconvertGS matches it pixel for pixel, and
the test suites check that ([BUILDING.md](BUILDING.md)).

## Segments

The program is one OMF load file of several segments, each under 64K: the main program
and one segment each for the Apple II and IIgs loaders, the other computers' loaders, the
save formats, Remap, the main windows (Desk), the True color filters, the views, the
monochrome conversions, the Extras, the help window, printing, TIFF Save Options and
Babelfish. A loader segment is called with `JSL` and finds the file, its length and the picture's
buffers in direct page (`src/Equates.s`); `src/SegLib.s` holds the helpers each loader
segment includes.

## Source layout

- `src/MegaconvertGS.s`: the program: start-up, the menus, loading and saving
- `src/File.s`, `src/Stream.s`: reading and writing files
- `src/Formats.s`: Super Hi-Res formats, and recognising a file (by its type, signature,
  name and size, in that order across the loaders)
- `src/True.s`: true colour pictures and fitting them to the screen
- `src/BMP.s`, `src/GIF.s`, `src/PNG.s` with `src/Inflate.s`, `src/JPEG.s`: modern formats
  (JPEG baseline and progressive: a progressive picture's coefficients are kept block by
  block while its scans add to them, and turned into pixels at the end)
- `src/Apple.s`: Apple II and IIgs formats (a segment of its own), with `src/WOA.s`
  (Works of Art pages, as monochrome images), `src/PSPanel.s` (Print Shop IIgs full
  panels, load format 74: type $F8, aux type $C324; byte 0 says which colour planes
  follow, bit k for the graphic's colour code k; then the planes, 364 rows of 55 bytes
  each, as one PackBits stream whose $80 packet is a 16-bit count and a byte; the codes
  of overlapping planes are ORed, as the inks print, and the 440 x 364 dots become a
  true colour picture in the standard 320 mode colours; its Info on format text is in
  `src/SaveMore.s`, as Desk had no room) and `src/Glyphs.s`, the Apple II character
  set drawn from the Print Char 21 font by Kreative Software (`test/glyphs.swift`)
- `src/Other.s` with `src/OtherPC.s`, `src/TIFF.s`, `src/TGA.s`, `src/PICT.s`, `src/ZX.s`,
  `src/MSX.s`, `src/CPC.s` and `src/Atari8.s`: the other computers' formats (a segment of
  its own)
- `src/SegLib.s`: helpers each loader segment includes
- `src/Save.s`: the save formats (a segment of its own)
- `src/Screen.s`: full-screen view, and the title picture at start-up
- `src/RemapSeg.s` with `src/RemapRender.s`, `src/RemapUI.s` and `src/UILib.s`: Remap:
  scaling, palettes, rendering, multipalette and the Remap dialog (a segment of its own)
- `src/Desk.s` with `src/DeskLists.s`, `src/FormatInfo.s`, `src/ImgWin.s` and
  `src/ImgData.s`: SuperConvert's main windows: Load formats, Save formats and the image
  window (screen or true colour image, zoom, info bar pop-ups), and the Info on format
  texts (a segment of its own); `test/make_lists.py` makes the lists from SuperConvert's,
  `test/make_imgdata.py` takes the dither table and info bar icons from its program file
- `src/Filter.s` with `src/FilterUI.s`, `src/TrueDlg.s`, `src/FilterTabs.s`,
  `src/FilterMed.s` and `src/FilterData.s`: the True color menu: filters, rotate/flip,
  the Factor, Rotate/flip, image info and progress dialogs (a segment of its own;
  `test/make_filter_tables.py` makes the tables that match GS Remap's arithmetic)
- `src/View.s` with `src/ViewData.s`: View full screen, half size, X4 magnified and
  approximation (a segment of its own)
- `src/ImgTools.s` (in the Desk segment): the image window's tools: selection and its
  marching ants, pixel peek, the pointer's shapes, the tool and action pop-ups, keys, Use
  image's palette; `src/Actions.s` (main program): Crop to selection and Discard
- `src/LoadMulti.s` (in the Desk segment) and `src/LoadConv.s`: Load & convert's file
  dialog (SuperConvert's template, check boxes and file filter) and the load queue
- `src/Extras.s` with `src/SysInfo.s`, `src/Examine.s` and `src/Oscope.s`: Preferences,
  Available font list, More available fonts, Font key chart, the System info report, File >
  Examine file and Screen > Oscilloscope Art (a segment of its own); `src/Prefs.s`: what
  the options change
- `src/SaveDlg.s` and `src/SaveOpts.s` (in the Save segment): Save conversion's size,
  alignment and warning dialogs, Hex data's options, the GIF upload note and progress, the
  Finder icon's criteria; `src/True640.s` (in the Mono segment): Convert to true color's
  640 mode window (Exact or Smoothed)
- `src/MonoSeg.s` with `src/MonoDlg.s` and `src/MonoData.s`: monochrome images: the
  conversions to and from them and their dialogs (a segment of its own;
  `test/make_monodata.py` takes the dialogs' menus and icons from SuperConvert)
- `src/TiffOpt.s`: TIFF Save Options (a segment of its own)
- `src/Babel.s`: the Babelfish imports and exports (a segment of its own)
- `src/Test.s`: test commands read from `MC.TEST`
- `src/Equates.s`: toolbox and GS/OS call numbers, direct page, format numbers
- `src/macros/Macs.s`: call and push macros
- `src/link.s`: Merlin 32 link file
- `help/MCGS.Help.txt`: the help text; `art/`: the title picture and the script that adds
  its credits
- `test/`: emulator test scripts and the scripts that make the test pictures;
  `test/speed/`: models and exactness checks for the speed plan

## Reference documents

- `superconvert-ui-data.md` (and `.json` for scripts): SuperConvert's windows, lists,
  menus and dialogs as read from its program file
- `superconvert-image-window.md`: the image window and its views
- `superconvert-truecolor.md`: the True color and Monochrome menus
- `superconvert-file.md`: the File menu
- `superconvert-screens.md`: notes from screenshots of the original, for matching its look
- `superconvert-extras.md`: the Apple, Edit and Extras menus and the extra Screen menu
  commands
- `superconvert-formats-extra.md`: Works of Art, the desktop INIT, New Print Shop and
  Babelfish
- `speed-plan.md`: where the time went, what was changed and the measured gains

## History

- **Milestone 1, the desktop shell:** starts the tools, shows the menu bar and a window,
  About and Quit.
- **Milestone 2:** opens $C1 screens, Apple Preferred, PackBytes and PaintWorks pictures
  (320 and 640 mode); saves as Apple Preferred, $C1 and PackBytes; full-screen view;
  Remap to 320 mode with a calculated palette and pattern dither, matching GS Remap
  exactly.
- **Milestone 3, true colour pictures:** PNG (every colour type and bit depth,
  interlaced, transparency), GIF (87a/89a, interlaced, transparency), BMP (1-32 bits,
  OS/2 and Windows headers) and baseline JPEG (grey or colour, any 1x/2x sampling, restart
  markers). A picture larger than the screen is fitted to it with GS Remap's scale steps
  and box averaging, then remapped.
- **Milestone 4, Apple II and IIgs formats:** HiRes and Double HiRes (colour or black &
  white), Print Shop graphics (and the IIgs colour ones and library), ThunderScan scans,
  TDM text screens, DreamGrafix (256 and 3200 colours), Paintworks Gold, Finder icons, AST
  and ComputerEyes digitizer files, and "3200 color" pictures (plain, ".3201" and
  compressed). Open recognises most of them by type, size or contents.
- **Milestone 5, the other computers' formats:** Atari ST (Degas, Degas Elite,
  Neochrome, Tiny, Spectrum 512 plain and compressed), Amiga IFF (ILBM with HAM, Extra
  HalfBrite and 24-bit, and DeluxePaint PBM), Commodore 64 (Doodle, Koala, Print Shop),
  Macintosh (MacPaint three ways, ScreenMaker), PC (GEM IMG, PC Paintbrush, FliAway
  frames), Unix (Sun Rasterfile, SGI, PBM/PGM/PPM), CompuServe RLE, IPI, QRT and TIFF.
  Black & white pictures taller than a screen become true colour pictures.
- **Milestone 6, save formats:** Apple Preferred, $C1, PackBytes, PaintWorks, Finder
  icons (a new file, or added to one), icon resources (a new resource file, or added to
  one), hex data, GIF, PNG and TIFF. GIF, PNG and TIFF show the picture as GS Remap does,
  with square pixels. Icons use GS Remap's default settings.
- **Milestone 7, Remap modes and options:** SuperConvert's Remap dialog, drawn pixel for
  pixel as the original: the graphic mode (320 x 200 in 16 colours, 640 x 200 in 4, 640
  dither mode, multipalette with a palette for each line), the palette (default, greys,
  calculated, the picture's current one, or another from Get other...), the rendering
  (closest match, pattern dither, error diffusion for grey palettes), the picture's
  distinct colours, and the size in scale steps with two scroll bars and a diagram of the
  size against a grid of screens. Quick remap makes a one-screen preview. Every
  combination matches GS Remap pixel for pixel.
- **Milestone 8, SuperConvert's main screen,** matching the original's start screen pixel
  for pixel: the Load formats window with SuperConvert's ten computer types and their
  formats, icons, Info on format and Load...; the Save formats window; the screen image
  window with its title, info bar and scroll bars; SuperConvert's menu bar. Load & convert
  loads with the chosen format, Re-convert last file loads the same file again, and a
  true colour picture opens the Remap dialog once loaded.
- **Milestone 9, the True color menu and the image window, as SuperConvert's:** the
  filters with exactly GS Remap's results and the original's Factor and progress dialogs;
  Rotate/flip with its turning "UP" preview; True color image info; Convert to true color
  (640 mode screens Exact or Smoothed); the image window's views of the screen, true
  colour and monochrome images; View full screen, half size, X4 magnified and
  approximation; monochrome images (Convert to monochrome, the Monochrome menu, Negative)
  as the original's documented algorithms; Store palette; Use as desktop background and
  Revert to normal desktop; Exchange load/save paths; Copy, Cut and Close; the image
  window's tools (selections with marching ants, pixel peek, SuperConvert's cursors, keys,
  Crop to selection, Discard, Use image's palette); Load & convert with SuperConvert's
  file dialog and filter, folders and the load queue; Preferences (saved in MCGS.Prefs);
  the Extras (font lists, key chart, System info report); Examine file; Save conversion's
  dialogs and the formats' own save windows; Oscilloscope Art; Works of Art pages; the
  desktop background INIT (MegaconvertGS's own INIT, which puts the picture on the
  desktop at start-up from SYSTEM.SETUP); TIFF Save Options; PNG save options; Help! and
  Menu item help with MegaconvertGS's own help text; File > Print alignment page.
- **Speed:** remapping, opening PNG and JPEG files, saving, the monochrome conversions,
  two filters and the image window made faster with the same results
  ([speed-plan.md](speed-plan.md)); a second round for JPEG (Huffman lookups, the IDCT and
  colour rows), and progressive JPEGs larger than about 256 x 128 opened; a second round
  for the fitted remap (each column's quotient table worked out once a line).
- **Formats SuperConvert didn't have:** Truevision Targa (TGA: colour-mapped, true colour
  and grey, 8 to 32 bits, run-length coded or not) and Macintosh PICT (version 1 and 2,
  with or without the 512-byte header: the bit maps and pixel maps in it, 1 to 32 bits)
  in Load formats and Open, progressive JPEG, and Save as BMP (8 bits with the screen
  image's colours, square pixels as GS Remap's PNG). Open tries TGA and PICT by name (and
  PICT's signature) before the Apple formats' size guesses; a file so named that isn't
  one goes on to the other formats.
- **Four computer types SuperConvert didn't have**, after Unix machines in Load formats:
  the Amstrad CPC (its 16K screen memory, with or without the AMSDOS header, which is
  known by its checksum, or packed by OCP Art Studio in "MJH" blocks; the mode and the
  inks' colours come from the .PAL file beside it, which Formats.s reads for any .SCR
  file and passes to the Other segment; without one, mode 0, 1 and 2 each have an entry,
  Open takes mode 1, and the inks have their start-up colours; mode 2 in 640 mode), the
  Atari 8-bit (MicroPainter, Graphics 8 and Graphics 9 screens, in colours from
  `test/make_atari8_pal.py`'s approximation of the Atari's 256), the ZX Spectrum (its screen: 6912 bytes in the Spectrum's line order, a colour pair for
  each 8 x 8 cell; a screen image in its 15 colours) and the MSX (BSAVE files: Screen 2
  with its name, pattern and colour tables as a screen image; Screen 5, 7 and 8 as true
  colour pictures, with the file's palette if it holds it, else the MSX2's own). Open
  knows them by their name's ending (.SCR, .SC2, .SC5, .GE5, .SC7, .SC8), and a
  Spectrum screen by its size; a .SCR file of 6912 bytes or less is a Spectrum screen,
  a larger one a CPC screen.
- **Apple II save formats** (Save.s, save numbers 17-20): HiRes and Double HiRes, colour
  and black & white, as $06 files with aux type $2000 (Double HiRes: the auxiliary half
  first), written so Apple.s loads them back. Each place on the Apple II screen (140 or
  280 across, 192 down) takes the average of the picture's pixels it covers (point
  sampling an already dithered picture made stripes), then Floyd-Steinberg error
  diffusion (7, 3, 5 and the rest of 16ths, rounded down, dropped at the edges) to the
  closest colour by the squared channel differences / 4: one of the 16 in Double HiRes; a
  dot pair in HiRes (black, white, or the colour of its even or odd dot), each byte's
  colour pair chosen first by its pairs' closest colours (blue and orange where more want
  them than violet and green); 3R + 6G + B against half of white for black & white. A
  picture in the Apple II colours (Remap's Other palettes "Apple II LoRes/Double HiRes
  colors" and "Apple II HiRes colors" hold exactly them) has no errors to spread, and
  Double HiRes pictures save back as they were loaded. Divisions by 2, 3 and 4 have
  shortcuts. On a 2.8 MHz IIgs a 320 x 200 screen takes 37 s (HiRes colour), 17 s (HiRes
  black & white), 41 s (Double HiRes colour) and 30 s (Double HiRes black & white). The
  segment was at the 64K limit: the new code keeps its line buffers in GIF's LZW tables,
  and PNG's two line buffers moved there too.
- **Desktop background INIT, standard colors** (save number 41): the Apple II save engine
  as kind 12 (11 unused), 640 x 200 places in the standard 640 mode colours: even columns
  choose among black, red, green and white, odd ones among black, blue, yellow and white
  (Save.s's colours 23, 24, 25, 16 and 23, 17, 20, 16; 24 and 25 are the standard table's
  $F00 and $0F0), sized as a screen (as HiRes: 5 x width against 8 or 16 x height), light
  blue (white and blue by the column, the $DD of the desktop message) outside a picture that
  keeps its proportions. Each finished row goes to `src/DeskSave.s` in the SaveMore segment
  (`DeskRow`), which writes it as 640 mode pixels into a desktop message ($DD x 6, $0001,
  200 lines of 160 bytes); `DeskEnd` gives it to SaveDesk (`SaveDesk2`, past the check for
  more than 16 colour tables, which the picture saved here never has). The engine's line
  buffers (errors, sums, each place's columns) were spaced for 640 places for this.
- **Print Shop IIgs full panel** (save number 40): the Apple II save engine in Save.s
  as kind 10 (odd kinds are black and white, so 9 is unused), 440 x 364 places in the
  Print Shop IIgs graphic's eight colours on white paper, the size option keeping about
  23 x 19 (the panel's 110 x 91, rounded so the 16-bit fitting arithmetic holds). Each
  finished row goes to `src/PanelSave.s` in the SaveMore segment (`PanelRow`), which keeps
  a plane for each colour code in a 140140-byte buffer; `PanelPack` then writes the plane
  mask and the used planes as one PackBits stream, as Print Shop IIgs's own panels are
  packed: runs of 3 bytes or more (over 128: $80 and a 16-bit count), literals up to 128
  until three alike begin, packets crossing rows and planes. Save.s had about 300 bytes
  free, so only the dispatch and the kind's tables are there.
- **Apple II LoRes and Double LoRes** (save numbers 21, 22; load formats 72, 73 in the
  Other segment, `src/LoRes.s`): the text page, 1024 bytes (Double LoRes: the auxiliary
  page, then the main one, 2048 bytes), a byte two blocks, the top one in its low 4 bits,
  in LoRes's colour numbers (the Double HiRes ones with bits 1 and 3 swapped); Double
  LoRes's columns alternate between auxiliary and main memory, the auxiliary ones' bits
  turned right by one (the video turns them left). They load as 280 x 192 in 320 mode,
  a block 7 x 4 (Double LoRes: column k from 7k / 2), so a saved picture's places are
  exactly its blocks and it saves back as it was; Open takes 1024 and 2048-byte files
  this way. The saves dither as the other Apple II ones, 40 or 80 places across and 48
  rows down, $06 files with aux type $0400.
- **Packed Apple II pictures** (Apple's File Type Notes $08/$4000 and $08/$4001; save
  numbers 23-26): the HiRes or Double HiRes screen (the auxiliary half first) packed with
  PackBytes into a type $08 file. Saving makes the screen as the plain formats do, then
  packs it into a new buffer. Loading (Apple.s Unpack8) unpacks such a file into a
  buffer that stands for the file while the HiRes loaders read it, for Open and for the
  four HiRes entries in Load formats. Open also reads the mode byte of other type $08
  files (aux type below $4000, byte 120: 1-7 for HiRes colour or black & white, Double
  HiRes colour or black & white, pages 1 and 2; 0, which most files leave, is taken as
  unset). To fit, PNG's CRC table moved into GIF's tables and is made for each PNG.
  Type $08 files of up to 16K that are not a whole screen (Formats.s FotPacked, FotShort,
  as GS Commander reads them): many are PackBytes data with aux type $0000, so Open first
  unpacks them into a 16K buffer, before any other format, and takes the result when all
  of the file was used and it gave 8184-8192 (HiRes) or 16376-16384 bytes (Double HiRes).
  Otherwise the file goes the usual way, and if no Apple format takes it, it is padded
  with zeros to 8192 or 16384 bytes (a file saved without its last bytes), before the
  guesses by contents that would read it as PaintWorks.
- **Apple II save options** (SaveOpts.s A2Opts, a window in the style of PNG save
  options, shown when the save's dialogs are; the choices kept for the next save): the
  dithering, error diffusion, pattern (a 4 x 4 Bayer offset, (2n - 15) x 5 on each colour
  channel or x 80 on black & white's 0-2550, before the closest colour) or none; and the
  size, the whole screen or the picture's proportions (A2Fit: a full IIgs screen in either
  mode fills the Apple II one; the shorter side rounded, centred). Places outside the
  picture are black, and no errors go into or out of them. Tests set the choices with
  `A2OPT d f`. To fit, PNG's fixed-code table and the Apple II savers' divide-by-3 table
  are made in GIF's tables for each save.
- **Four more Commodore 64 formats:** Art Studio (hires, 9009 bytes) and Advanced Art
  Studio (multicolour, 10018 bytes), the same parts as Doodle and Koala in another order;
  FLI Graph (17409 bytes: new screen colours on every line; the first three columns, which
  the C64 can't show, black); Amica Paint (a Koala picture packed, unpacked into a buffer
  that stands for the file). Open knows them by size or name (.ART, .AAS, .MPIC, .FLI,
  .AMI). Advanced Art Studio's packed files aren't read. The layouts were checked against
  RECOIL's. Art Studio's loader also takes 9002 and 9003-byte hires pictures (the same
  parts without its last bytes: Interpaint, Gigapaint and others; by size or .IPH), and
  the Print Shop screen decoder any 8002-byte bitmap (by size or .HIR), as found on the
  C64 picture disks.
- **A title picture at start-up** (`MCGS.Title`, a $C1 screen beside the program: until
  a click, a key or 3 seconds; none if the file isn't there).
- **More Apple II pictures** (Apple.s, Formats.s PairDHR; CiderPress2, fhpack and
  bmp2dhr's sources): LZ4FH, fadden's packed HiRes (type $08, aux type $8066: magic $66,
  then tokens of literal and match lengths, a match's place counted from the screen's
  start), unpacked into the 8192 bytes HiRes is read from; Double HiRes in two files,
  NAME.BIN (main memory) and NAME.AUX (auxiliary), 8184 or 8192 bytes each (Beagle
  Graphics, bmp2dhr's option A), joined when either is opened with no format or a Double
  HiRes one chosen (a lone .BIN stays HiRes); bmp2dhr's picture pieces ("DHR" or "DHM",
  the bytes a row, 4 for 7 dots, the rows, then each row's auxiliary and main halves)
  placed on a black screen, the picture the piece's size; .A2FM names as Double HiRes
  black & white. Dazzle Draw's and bmp2dhr's A2FC files are the 16384-byte Double HiRes
  read before. Open now takes a 320 x 200 PPM, which is a ComputerEyes file's size, for
  what it is. The build refuses / ^ # inside an Info on format text (AlertWindow's
  codes), which had broken the two True Color Babelfish texts in 1.4.
- **Apple Preferred pictures larger than the screen or with 3200 colors** (Formats.s
  ApfBig): all blocks are found first, then MAIN is read; a picture wider than a screen
  (320 pixels in 320 mode, 640 in 640 mode), taller than 200 lines, or with a MULTIPAL
  block holding a colour table for every line becomes a true colour picture of its whole
  size, each line in its MULTIPAL table or else the MAIN table its mode names, as GS
  Remap reads them (it was cut to one screen, and MULTIPAL left out). PaintWorks Gold's
  640 mode files stay screens. The image window's test commands (`DESK`) do nothing
  without the window (zoom with no picture had crashed).
- **Babelfish** (Babel.s; superconvert-formats-extra.md 4 and Seven Hills' programming
  manual, the PDF beside the freeware archive at speccie.uk): SuperConvert's four
  External entries. Load & convert opens Babelfish's Open dialog (BFGetFile) and the
  chosen translator imports (BFImportThis, then BFRead until done): a PixelMap that fits
  the screen (160 bytes x 200 lines) becomes the screen image with its SCBs and every
  colour table sent, its mode taken from line 0's SCB when SCBs come (MacPaint's LocInfo
  says 320 mode); a larger one, and every True Color image, a true colour picture.
  Save conversion opens Babelfish's Export dialog (BFPutFile, SuperConvert's prompt, the
  picture's name). The true colour picture goes in one Write (the PBM/PGM/PPM translator,
  the only True Color exporter, writes one block and refuses the next; GS/OS writes a
  block crossing banks). Without the dialogs (tests, Re-convert last file) a file is
  imported by the translator ranking it highest, bit 15 of the ranking ("could look
  closer") aside, which Babelfish's own sort does not do; by name (`BFNAME`) in tests;
  and Re-convert uses the translator of the last import. Babelfish starts on first use,
  under SuperConvert's "Loading Babelfish..." note, and shuts down at Quit; without it
  the import or export says "Unable to startup Babelfish." Unlike SuperConvert, the
  current image stays when the dialog is cancelled, and True Color Export makes the true
  colour picture first if there is only a screen image.

## Not done yet

- SuperConvert's New Print Shop graphics entry is left out of Load formats: SuperConvert
  never loaded it either, and no description of its Apple II files was found.
- Print (normal), Print (enhanced) and Print banner: copying the picture to the printer
  port fails with error $1212 under MAME's System 6.0.4 driver once a page holds more than
  a small area, in strips or tiles alike.
- SuperConvert's "more than one way" window has nothing to ask here: MegaconvertGS's PNG
  saves the screen image, and TIFF Save Options asks for the image itself.
