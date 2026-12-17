expect = require('chai').expect
Plugin = require('../src/index')

describe "Plugin", ->
  beforeEach ->
    @plugin = new Plugin
      paths:
        public: 'public'

  it "should be an object", ->
    expect(@plugin).to.be.ok

  it "should have onCompile method", ->
    expect(@plugin.onCompile).to.be.an.instanceof(Function)

  describe 'constructor', ->
    context 'when default', ->
      it "should have targets", ->
        expect(@plugin.targets[0].path).to.be.eql 'public'
        expect(@plugin.targets[1].path).to.be.eql 'public/javascripts'
        expect(@plugin.targets[2].path).to.be.eql 'public/stylesheets'

    context 'when configured', ->
      beforeEach ->
        @plugin = new Plugin
          paths:
            public: 'public'
          plugins:
            gzip:
              paths:
                javascript: 'js'
                stylesheet: 'css'

      it "should have targets", ->
        expect(@plugin.targets[0].path).to.be.eql 'public'
        expect(@plugin.targets[1].path).to.be.eql 'public/js'
        expect(@plugin.targets[2].path).to.be.eql 'public/css'

  describe 'onCompile', ->
    fs = require 'fs'
    os = require 'os'
    sysPath = require 'path'
    zlib = require 'zlib'

    content = '<html>' + 'compress me '.repeat(500) + '</html>'

    write = (path, data) ->
      fs.mkdirSync sysPath.dirname(path), recursive: yes
      fs.writeFileSync path, data

    build = (root, options = {}) ->
      new Plugin
        optimize: yes
        paths:
          public: root
        plugins:
          gzip: options

    beforeEach ->
      @root = fs.mkdtempSync sysPath.join(os.tmpdir(), 'gzip-brunch-')
      @html = sysPath.join @root, 'index.html'
      write @html, content

    afterEach ->
      fs.rmSync @root, recursive: yes, force: yes

    it "compresses later targets when an earlier directory is missing", ->
      css = sysPath.join @root, 'stylesheets', 'app.css'
      write css, content
      ico = sysPath.join @root, 'favicon.ico'
      write ico, content

      await build(@root).onCompile()
      expect(fs.existsSync "#{css}.gz").to.be.true
      expect(fs.existsSync "#{ico}.gz").to.be.true

    it "compresses the whole file before removing the original", ->
      await build(@root, removeOriginalFiles: yes).onCompile()
      expect(fs.existsSync @html).to.be.false
      gz = fs.readFileSync "#{@html}.gz"
      expect(zlib.gunzipSync(gz).toString()).to.eql content

    it "writes gzip and brotli files before removing the original", ->
      options = removeOriginalFiles: yes, brotli: {enable: yes}
      await build(@root, options).onCompile()
      expect(fs.existsSync @html).to.be.false
      gz = fs.readFileSync "#{@html}.gz"
      br = fs.readFileSync "#{@html}.br"
      expect(zlib.gunzipSync(gz).toString()).to.eql content
      expect(zlib.brotliDecompressSync(br).toString()).to.eql content

    it "renames the finished gzip file to the original name", ->
      await build(@root, renameGzipFilesToOriginalFiles: yes).onCompile()
      expect(fs.existsSync "#{@html}.gz").to.be.false
      gz = fs.readFileSync @html
      expect(zlib.gunzipSync(gz).toString()).to.eql content

    it "renames the finished brotli file to the original name", ->
      options = renameBrotliFilesToOriginalFiles: yes, brotli: {enable: yes}
      await build(@root, options).onCompile()
      expect(fs.existsSync "#{@html}.br").to.be.false
      br = fs.readFileSync @html
      expect(zlib.brotliDecompressSync(br).toString()).to.eql content
