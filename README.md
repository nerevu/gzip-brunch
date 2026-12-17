# gzip-brunch [![CI](https://github.com/nerevu/gzip-brunch/actions/workflows/ci.yml/badge.svg)](https://github.com/nerevu/gzip-brunch/actions/workflows/ci.yml)

Adds gzip and brotli compression to [brunch](https://brunch.io).

A fork of [banyan/gzip-brunch](https://github.com/banyan/gzip-brunch) that adds brotli
compression and compresses SVG, ICO, and XML files as well as HTML, JS, and CSS.

## Usage

Install the plugin via npm with:

```
$ npm install --save-dev @nerevu/gzip-brunch
```

The plugin only runs when brunch optimizes, e.g.

```
$ brunch build --production
```

It writes a `.gz` file (and a `.br` file when brotli is enabled) next to each matching file
in these directories. Subdirectories aren't traversed.

| Files | Directory |
|---|---|
| `*.html` | `public` |
| `*.js` | `public/<paths.javascript>` |
| `*.css` | `public/<paths.stylesheet>` |
| `*.svg` | `public/<paths.image>` |
| `*.ico`, `*.xml` | `public/<paths.root>` |

## Config

Set options in the `config.plugins.gzip` object.

```coffeescript
config =
  plugins:
    gzip:
      paths:
        javascript: 'javascripts'
        stylesheet: 'stylesheets'
        image: 'images'
        root: ''
      quality: 9
      removeOriginalFiles: false
      renameGzipFilesToOriginalFiles: false
      renameBrotliFilesToOriginalFiles: false
      brotli:
        enable: true
        quality: 11
```

| Option | Default | Description |
|---|---|---|
| `paths.javascript` | `javascripts` | JS directory, relative to `public` |
| `paths.stylesheet` | `stylesheets` | CSS directory, relative to `public` |
| `paths.image` | `images` | SVG directory, relative to `public` |
| `paths.root` | `''` | ICO and XML directory, relative to `public` |
| `quality` | `9` (best compression) | gzip compression level |
| `removeOriginalFiles` | `false` | delete the original files after compressing |
| `renameGzipFilesToOriginalFiles` | `false` | rename `.gz` files to the original file names |
| `renameBrotliFilesToOriginalFiles` | `false` | rename `.br` files to the original file names |
| `brotli.enable` | `false` | also write brotli (`.br`) files |
| `brotli.quality` | `11` (max quality) | brotli quality level |

The original file is removed or renamed over only after every compressed file is
written. If more than one of `removeOriginalFiles`, `renameGzipFilesToOriginalFiles`,
and `renameBrotliFilesToOriginalFiles` is set, the first one in that order wins.

## CHANGELOG

* 1.4.1 (17 Dec 2026) - Fixes removing or renaming originals before compression finished, and skips missing directories instead of stopping.
* 1.4.0 (17 Dec 2026) - Published as `@nerevu/gzip-brunch`. Adds brotli compression, SVG, ICO, and XML support, and requires node 26 and npm 12.
* 1.3.0 (03 May 2014) - Enhancement for renaming option [#6](https://github.com/banyan/gzip-brunch/pull/6).
* 1.2.0 (20 Feb 2014) - Changed [#3](https://github.com/banyan/gzip-brunch/pull/3) behaviour as optionize. See [#5](https://github.com/banyan/gzip-brunch/pull/5)
* 1.1.0 (06 Feb 2014) - Original files are deleted when compressing is done: [#3](https://github.com/banyan/gzip-brunch/pull/3)
* 1.0.4 (28 Jan 2014) - Bumped for [#2](https://github.com/banyan/gzip-brunch/issues/2)
* 1.0.1 (10 Jan 2014) - Update docs
* 1.0.0 (29 Sep 2013) - Initial release

## License

MIT, see [LICENSE](LICENSE).
