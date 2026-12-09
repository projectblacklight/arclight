[![Gem Version](https://badge.fury.io/rb/arclight.svg)](https://badge.fury.io/rb/arclight)
[![npm version](https://badge.fury.io/js/arclight.svg)](https://badge.fury.io/js/arclight)
![Build Status](https://github.com/projectblacklight/arclight/workflows/CI/badge.svg)
[![All Contributors](https://img.shields.io/badge/all_contributors-17-orange.svg?style=flat-square)](CONTRIBUTORS.md)
[![Code Climate Test Coverage](https://codeclimate.com/github/projectblacklight/arclight/badges/coverage.svg)](https://codeclimate.com/github/projectblacklight/arclight/coverage)

# ArcLight

A Rails engine supporting discovery of archival materials, based on [Blacklight](https://projectblacklight.org/)


## Requirements

* [Ruby](https://www.ruby-lang.org/en/) 3.3 or later
* [Rails](http://rubyonrails.org) 8.1 or later
* Solr 9 or later (including Solr 10), with the `analysis-extras` module enabled (e.g. `SOLR_MODULES=analysis-extras`)

## Installation

[Installing ArcLight](https://github.com/projectblacklight/arclight/wiki/Creating,-installing,-and-running-your-ArcLight-application) is straightforward in a Rails environment.

Basically, add this line to your application's `Gemfile`:

```ruby
gem 'arclight'
```

And then execute:

```sh
$ bundle
```

Or install it yourself as:

```sh
$ gem install arclight
```

For further details, see our [Installing ArcLight](https://github.com/projectblacklight/arclight/wiki/Creating,-installing,-and-running-your-ArcLight-application) documentation.

## Usage

Arclight is a Ruby gem designed to work with archival data. It can be installed on a server or virtual server. Once running, finding aids in the form of archival collection data can be imported into Arclight through an indexing process. Institutional and repositories data can also be added to Arclight (Currently this requires a developer. Configuration pages will be added for this in future versions). Additional finding aids can be added at any time.

After data indexing, Arclight can to be used to search, browse, and display the repositories (sets of collections), collections, and components within collections. Globally available search allows filtering on several types of terms (Keyword, Name, Place, etc.). Once a search is begun, it can be further narrowed using facets on the left side of the search page. Selecting a search result goes directly to that results show or display page. Also global available are buttons for Repositories and Collections which can be used an any time.

Browsing allows you to view the Overview or Contents (when it exists) of a collection. The Overview tab displays top level metadata about the collection. The Contents tab displays an outline view of a next level of the collection. You can expand each level by selecting (clicking). Selecting a component in the Contents views goes to a component page which shows the metadata for it.

Some pages include an inline view tab to the right of an item which will expand the Contents further.

See the [ArcLight demo](https://arclight-demo.projectblacklight.org/) and [ArcLight MVP Wiki](https://github.com/projectblacklight/arclight/wiki) for usage.

See [Arclight Major Features](https://github.com/projectblacklight/arclight/wiki/Arclight-Major-Features) for a list of features.

### Indexing of EAD content
The easiest way to index a EAD 2002 file is using the `rails arclight:index` task:

```sh
FILE=spec/fixtures/ead/sample/large-components-list.xml SOLR_URL=http://127.0.0.1:8983/solr/blacklight-core bundle exec rails arclight:index
```
ArcLight uses [Traject](https://github.com/traject/traject) as a a high performance way of transforming documents for indexing into Solr.

See the [Indexing EAD in ArcLight](https://github.com/projectblacklight/arclight/wiki/Indexing-EAD-in-ArcLight) wiki page for more details on how to index EAD files into ArcLight with Traject.

#### Seed example EAD files

```sh
bundle exec rake arclight:seed
```

### Customizing styles

ArcLight's stylesheet is plain CSS, so your application doesn't need Sass to use it. The install generator adds it to your application's stylesheet after Bootstrap and Blacklight:

* Without Sass, `app/assets/stylesheets/application.css` loads it from the gem:

  ```css
  @import url("arclight.css");
  ```

* With Sass (e.g. `cssbundling-rails`), `app/assets/stylesheets/application.bootstrap.scss` inlines it from the `arclight` npm package, so that it comes after Bootstrap. (Sass moves `@import url(...)` rules to the top of its output.)

  ```scss
  @import "arclight/app/assets/stylesheets/arclight";
  ```

To customize it, override its custom properties (or Bootstrap's `--bs-*` properties) in your own stylesheet, for example:

```css
:root {
  --al-search-highlight-bg: #fde68a;
  --al-online-icon-color: #0a7c3e;
}
```

The `--al-*` properties are defined at the top of [`arclight.css`](app/assets/stylesheets/arclight.css), including separate values for Blacklight's light and dark themes.

Applications generated with ArcLight 1.x imported ArcLight's Sass sources instead. To upgrade, replace `@import "arclight";` in `app/assets/stylesheets/application.bootstrap.scss` with `@import "arclight/app/assets/stylesheets/arclight";`, delete `app/assets/stylesheets/arclight.scss`, and move any Sass variable overrides (e.g. `$online-icon-color`) to the corresponding custom properties.

## Resources

* General
  * [ArcLight demo site](https://arclight-demo.projectblacklight.org/)
  * [ArcLight Github wiki](https://github.com/projectblacklight/arclight/wiki): developer/implementor documentation
  * [Blacklight wiki](https://github.com/projectblacklight/blacklight/wiki)
  * Use the [ArcLight Google Group](http://groups.google.com/d/forum/arclight-community) to contact us with questions
* ArcLight MVP:
  * [MVP sprint demo videos](https://www.youtube.com/playlist?list=PLMdUaIJ0G8QgbuDCUVvFhTSTO96N37lRA)

## Contributors

See the [CONTRIBUTORS](CONTRIBUTORS.md) file.

## Development

### Branches

* The `main` branch is for new development for the upcoming 2.0.0 release.
* The `1.x` series is on the [release-1.x](https://github.com/projectblacklight/arclight/tree/release-1.x) branch

### Start Solr

ArcLight requires Solr to be running. The test suite (`bundle exec rake`) and the development server (`bundle exec rake arclight:server`) start Solr for you and stop it when they finish:

* If Docker is installed and running, Solr runs in Docker using `docker-compose.yml`.
* Otherwise, Solr is downloaded and run with `solr_wrapper` (requires Java), using `.solr_wrapper`.

To use `solr_wrapper` even when Docker is available, set `SOLR_WRAPPER=true`:

```sh
$ SOLR_WRAPPER=true bundle exec rake arclight:server
```

To run a different Solr version in Docker, set `SOLR_VERSION` (for example `SOLR_VERSION=10.1.0`).

Solr runs on port 8983 by default. If something else is already using that port, set `SOLR_PORT` (for example `SOLR_PORT=8985 bundle exec rake`). The rake tasks will run Solr on that port and point the test app at it.

You can also start Solr yourself with `docker compose up`. The rake tasks will use that Solr and leave it running.

### Run the test suite

Ensure Rails is _not_ running (port 3000), and that nothing other than the Docker Solr above is using port 8983 (or `SOLR_PORT`), then:

```sh
$ bundle exec rake
```
If you find that the tests are failing when you run them on a Linux computer, you might need to install Google Chrome so the Selenium testing framework can run properly.

### Run a development server

```sh
$ bundle exec rake arclight:server
```

Then visit http://localhost:3000. It will also start Solr on port 8983 (see [Start Solr](#start-solr)) and index the fixture data.

### Run a console

You can also run `bin/console` for an interactive prompt that will allow you to experiment.

### Releasing

#### To release a new gem:

1. Update the version number in `lib/arclight/version.rb`
2. Run `bundle exec rake release`, which will create a git tag for the version, push git commits and tags, build the gem file (e.g., `gem build arclight.gemspec`) and push the `.gem` file to [rubygems.org](https://rubygems.org) (e.g., `gem push arclight-x.y.z.gem`).

#### To release the frontend sources:

When any of the javascript components in the gem are changed, this package should be published to NPM with the following steps:
1. [Install npm](https://www.npmjs.com/get-npm)
2. Bump the version number in `package.json`
3. run `npm publish` to push the javascript package to https://npmjs.org/package/arclight

ArcLight's stylesheet (`app/assets/stylesheets/arclight.css`) is plain CSS that applications load from the gem through the asset pipeline, so it doesn't need to be built or published to NPM.

## Contributing

[Bug reports](https://github.com/projectblacklight/arclight/issues) and [pull requests](https://github.com/projectblacklight/arclight/pulls) are welcome on ArcLight -- see [CONTRIBUTING.md](https://github.com/projectblacklight/arclight/blob/main/CONTRIBUTING.md) for details.
## License

The gem is available as open source under the terms of the [Apache 2 License](https://opensource.org/licenses/Apache-2.0).

ArcLight also uses embedded SVG icons from the [FontAwesome](https://fontawesome.com) project. These icons are unmodified and licensed [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). All of these icons have the license and attribution embedded in them.
