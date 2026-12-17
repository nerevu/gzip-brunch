fs      = require 'fs'
zlib    = require 'zlib'
sysPath = require 'path'
{pipeline} = require 'stream/promises'

textExts = [/\.html$/, /\.js$/, /\.css$/, /\.svg$/, /\.xml$/]
CONSTANTS = zlib.constants

module.exports = class Gzip
  brunchPlugin: yes

  constructor: (@config) ->
    @options = @config?.plugins?.gzip ? {}
    @options.brotli = @options.brotli ? {}

    @targets = [
      {
        path: @config.paths.public
        ext: /\.html$/
      }
      {
        path: @_joinToPublic @options.paths?.javascript or 'javascripts'
        ext: /\.js$/
      }
      {
        path: @_joinToPublic @options.paths?.stylesheet or 'stylesheets'
        ext: /\.css$/
      }
      {
        path: @_joinToPublic @options.paths?.image or 'images'
        ext: /\.svg$/
      }
      {
        path: @_joinToPublic @options.paths?.root or ''
        ext: /\.ico$/
      }
      {
        path: @_joinToPublic @options.paths?.root or ''
        ext: /\.xml$/
      }
    ]

  # Returns a promise that settles once every file is compressed. Brunch
  # doesn't await onCompile, so failures are logged and fail the build here.
  onCompile: (generatedFiles) ->
    return Promise.resolve() unless @config.optimize

    jobs = []

    for target in @targets
      continue unless fs.existsSync target.path

      for file in fs.readdirSync target.path when file.match target.ext
        jobs.push @_compressFile(target.path, file)

    Promise.all(jobs).catch (err) ->
      console.error "[gzip] #{err.message}"
      process.exitCode = 1

  # Write the compressed files first, and only then remove or replace the
  # original, since every compressor reads it.
  _compressFile: (path, file) ->
    inputPath = "#{path}/#{file}"
    gzPath = "#{inputPath}.gz"
    brPath = "#{inputPath}.br"
    compressions = [@_compress inputPath, gzPath, @_gzip()]

    if @options.brotli.enable
      compressions.push @_compress(inputPath, brPath, @_brotli(inputPath, file))

    await Promise.all compressions

    if @options.removeOriginalFiles
      fs.unlinkSync inputPath
    else if @options.renameGzipFilesToOriginalFiles
      fs.renameSync gzPath, inputPath
    else if @options.renameBrotliFilesToOriginalFiles and @options.brotli.enable
      fs.renameSync brPath, inputPath

  _compress: (inputPath, outputPath, compressor) ->
    input = fs.createReadStream inputPath
    output = fs.createWriteStream outputPath
    pipeline input, compressor, output

  _gzip: ->
    zlib.createGzip
      level: @options.quality or CONSTANTS.Z_BEST_COMPRESSION

  _brotli: (inputPath, file) ->
    isText = textExts.some (ext) -> file.match ext
    brotliMode = if isText then 'BROTLI_MODE_TEXT' else 'BROTLI_MODE_GENERIC'
    quality = @options.brotli.quality or CONSTANTS.BROTLI_MAX_QUALITY

    zlib.createBrotliCompress
      params:
        [CONSTANTS.BROTLI_PARAM_MODE]: CONSTANTS[brotliMode]
        [CONSTANTS.BROTLI_PARAM_QUALITY]: quality
        [CONSTANTS.BROTLI_PARAM_SIZE_HINT]: fs.statSync(inputPath).size

  _joinToPublic: (path) =>
    sysPath.join @config.paths.public, path
