<img alt='' src='screenshot.png' style='max-width: 600px'>

Fedora's repos contain a cross-compiled version of Hunspell. This
makefile downloads it, its dependencies, and dictionaries, then
repackages the minimal subset of files into a single .zip archive.

This isn't a generic Hunspell binaries distribution, but a bundle for
use with Emacs under Windows.

## Usage

1. Download an archive from `Releases` page.
2. Unpack it to, say, `$env:APPDATA/.emacs.d/hunspell-windows`.
3. Add to `~/.emacs`:

   ~~~
   (setq my-hunspell-dir (expand-file-name "~/.emacs.d/hunspell-windows"))
   (if (file-exists-p (file-name-concat my-hunspell-dir "src.txt"))
     (with-eval-after-load "ispell"
       (setq ispell-program-name
             (file-name-concat my-hunspell-dir "usr/bin/hunspell.exe"))
       (setenv "DICPATH" (file-name-concat my-hunspell-dir "usr/share/hunspell"))
       (setenv "DICTIONARY" "en_GB")))
   ~~~

## Build

(Tested on Fedora only.)

~~~
$ sudo dnf install bsdtar zip
$ make
~~~

The resulting .zip (~81MB) should be in `_out/x86_64` dir.

## License

MIT (for the files in this repo only, not for the bundle it makes)
