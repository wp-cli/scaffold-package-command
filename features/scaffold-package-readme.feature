Feature: Scaffold a README.md file for an existing package

  Scenario: Fails when invalid directory provided
    Given an empty directory

    When I try `wp scaffold package-readme bar`
    Then the bar directory should not exist
    And STDERR should be:
      """
      Error: Directory does not exist.
      """
    And the return code should be 1

  Scenario: Fails when invalid package provided
    Given an empty directory
    And a baz/empty file:
      """
      """

    When I try `wp scaffold package-readme baz`
    Then the baz directory should exist
    But the baz/README.md file should not exist
    And STDERR should be:
      """
      Error: Invalid package directory. composer.json file must be present.
      """
    And the return code should be 1

  Scenario: Scaffold a README.md based on the defaults
    Given an empty directory

    When I run `wp package path`
    Then save STDOUT as {PACKAGE_PATH}

    When I run `wp scaffold package wp-cli/default-readme`
    Then STDOUT should contain:
      """
      Success: Created package readme.
      """
    And the {PACKAGE_PATH}/local/wp-cli/default-readme/README.md file should exist
    And the {PACKAGE_PATH}/local/wp-cli/default-readme/README.md file should contain:
      """
      Installing this package requires WP-CLI v3.0 or greater. Update to the latest stable release with `wp cli update`.
      """
    And the {PACKAGE_PATH}/local/wp-cli/default-readme/README.md file should contain:
      """
      [![Testing](https://github.com/wp-cli/default-readme/actions/workflows/testing.yml/badge.svg)](https://github.com/wp-cli/default-readme/actions/workflows/testing.yml)
      """
    And the {PACKAGE_PATH}/local/wp-cli/default-readme/README.md file should contain:
      """
      *This README.md is generated dynamically from the project's codebase
      """
    And the {PACKAGE_PATH}/local/wp-cli/default-readme/README.md file should contain:
      """
      For support resources and next steps, see the WP-CLI Support page: https://make.wordpress.org/cli/handbook/support/
      """
    And the {PACKAGE_PATH}/local/wp-cli/default-readme/README.md file should contain:
      """
      wp package install wp-cli/default-readme:dev-main
      """
    When I run `wp package uninstall wp-cli/default-readme`
    Then STDOUT should contain:
      """
      Success: Uninstalled package.
      """

  Scenario: Scaffold a README.md based with custom repository branch
    Given an empty directory

    When I run `wp package path`
    Then save STDOUT as {PACKAGE_PATH}

    When I run `wp scaffold package wp-cli/custom-branch`
    Then STDOUT should contain:
      """
      Success: Created package readme.
      """
    # `wp scaffold package-readme --force` returns a warning
    And I try `wp scaffold package-readme {PACKAGE_PATH}/local/wp-cli/custom-branch --branch=custom --force`
    And the {PACKAGE_PATH}/local/wp-cli/custom-branch/README.md file should exist
    And the {PACKAGE_PATH}/local/wp-cli/custom-branch/README.md file should contain:
      """
      Installing this package requires WP-CLI v3.0 or greater. Update to the latest stable release with `wp cli update`.
      """
    And the {PACKAGE_PATH}/local/wp-cli/custom-branch/README.md file should contain:
      """
      [![Testing](https://github.com/wp-cli/custom-branch/actions/workflows/testing.yml/badge.svg)](https://github.com/wp-cli/custom-branch/actions/workflows/testing.yml)
      """
    And the {PACKAGE_PATH}/local/wp-cli/custom-branch/README.md file should contain:
      """
      wp package install wp-cli/custom-branch:dev-custom
      """
    And the {PACKAGE_PATH}/local/wp-cli/custom-branch/README.md file should contain:
      """
      *This README.md is generated dynamically from the project's codebase
      """

  Scenario: Scaffold a README.md requiring a nightly build
    Given an empty directory

    And a foo/composer.json file:
      """
      {
          "name": "wp-cli/foo",
          "require": {
              "wp-cli/wp-cli": ">=0.24.0-alpha"
          }
      }
      """

    When I run `wp scaffold package-readme foo`
    Then STDOUT should contain:
      """
      Success: Created package readme.
      """
    And the foo/composer.json file should contain:
      """
          "require": {
              "wp-cli/wp-cli": ">=0.24.0-alpha"
          }
      """
    And the foo/README.md file should exist
    And the foo/README.md file should contain:
      """
      Installing this package requires WP-CLI v0.24.0-alpha or greater. Update to the latest nightly release with `wp cli update --nightly`.
      """
  Scenario: Scaffold a README.md requiring the latest stable release
    Given an empty directory

    And a foo/composer.json file:
      """
      {
          "name": "wp-cli/foo",
          "require": {
              "wp-cli/wp-cli": "*"
          }
      }
      """

    When I run `wp scaffold package-readme foo`
    Then STDOUT should contain:
      """
      Success: Created package readme.
      """
    And the foo/composer.json file should contain:
      """
          "require": {
              "wp-cli/wp-cli": "*"
          }
      """
    And the foo/README.md file should exist
    And the foo/README.md file should contain:
      """
      Installing this package requires WP-CLI's latest stable release. Update to the latest stable release with `wp cli update`.
      """
  Scenario: Scaffold a readme with custom shields
    Given an empty directory
    And a foo/composer.json file:
      """
      {
          "name": "runcommand/profile",
          "description": "Quickly identify what's slow with WordPress.",
          "homepage": "https://runcommand.io/wp/profile/",
          "license": "GPL-2.0",
          "authors": [],
          "minimum-stability": "dev",
          "autoload": {
              "files": [ "command.php" ]
          },
          "require": {
              "wp-cli/wp-cli": "^3.0"
          },
          "require-dev": {
              "wp-cli/wp-cli-tests": "^5.0.0"
          },
          "extra": {
              "readme": {
                  "shields": [
                    "shield 1",
                    "shield 2",
                    "shield 3"
                  ]
              }
          }
      }
      """

    When I run `wp scaffold package-readme foo`
    Then the foo/README.md file should exist
    And the foo/README.md file should contain:
      """
      shield 1 shield 2 shield 3
      """

  Scenario: Scaffold a readme with a remote support body
    Given an empty directory
    And that HTTP requests to https://gist.githubusercontent.com/danielbachhuber/bb652b1b744cea541705ee9c13605dad/raw/195c17ebb8cf25e947a9df6e02de1e96a084c287/support.md will respond with:
      """
      HTTP/1.1 200 OK
      Content-Type: text/plain

      Support isn't free!
      """
    And a foo/composer.json file:
      """
      {
          "name": "runcommand/profile",
          "description": "Quickly identify what's slow with WordPress.",
          "homepage": "https://runcommand.io/wp/profile/",
          "extra": {
              "readme": {
                  "contributing": {
                    "body": "https://gist.githubusercontent.com/danielbachhuber/bb652b1b744cea541705ee9c13605dad/raw/195c17ebb8cf25e947a9df6e02de1e96a084c287/support.md"
                  }
              }
          }
      }
      """

    When I run `wp scaffold package-readme foo`
    Then the foo/README.md file should exist
    And the foo/README.md file should contain:
      """
      ## Contributing

      Support isn't free!
      """

  Scenario: Scaffold a readme with a pre, post and body for the section
    Given an empty directory
    And that HTTP requests to https://gist.githubusercontent.com/danielbachhuber/bb652b1b744cea541705ee9c13605dad/raw/195c17ebb8cf25e947a9df6e02de1e96a084c287/support.md will respond with:
      """
      HTTP/1.1 200 OK
      Content-Type: text/plain

      Support isn't free!
      """
    And a foo/composer.json file:
      """
      {
          "name": "runcommand/profile",
          "description": "Quickly identify what's slow with WordPress.",
          "homepage": "https://runcommand.io/wp/profile/",
          "extra": {
              "readme": {
                  "contributing": {
                    "pre": "[Visit Site](https://example.com)",
                    "body": "https://gist.githubusercontent.com/danielbachhuber/bb652b1b744cea541705ee9c13605dad/raw/195c17ebb8cf25e947a9df6e02de1e96a084c287/support.md",
                    "post": "I am after body."
                  }
              }
          }
      }
      """

    When I run `wp scaffold package-readme foo`
    Then the foo/README.md file should exist
    And the foo/README.md file should contain:
      """
      ## Contributing

      [Visit Site](https://example.com)

      Support isn't free!

      I am after body.
      """

  Scenario: Scaffold a readme with custom sections
    Given an empty directory
    And a foo/composer.json file:
      """
      {
          "name": "runcommand/profile",
          "description": "Quickly identify what's slow with WordPress.",
          "homepage": "https://runcommand.io/wp/profile/",
          "extra": {
              "readme": {
                  "sections": [
                    "Installing",
                    "Donating"
                  ],
                  "donating": {
                    "body": "Give me money!"
                  }
              }
          }
      }
      """

    When I run `wp scaffold package-readme foo`
    Then the foo/README.md file should exist
    And the foo/README.md file should contain:
      """
      Quick links: [Installing](#installing) | [Donating](#donating)
      """
    And the foo/README.md file should contain:
      """
      ## Donating

      Give me money!
      """

  Scenario: Scaffold a readme without the powered by
    Given an empty directory
    And a foo/composer.json file:
      """
      {
          "name": "runcommand/profile",
          "description": "Quickly identify what's slow with WordPress.",
          "homepage": "https://runcommand.io/wp/profile/",
          "extra": {
              "readme": {
                  "show_powered_by": false
              }
          }
      }
      """

    When I run `wp scaffold package-readme foo`
    Then the foo/README.md file should exist
    And the foo/README.md file should not contain:
      """
      *This README.md is generated dynamically from the project's codebase
      """

  Scenario: Error when commands are specified but not present
    Given an empty directory
    And a foo/composer.json file:
      """
      {
          "name": "runcommand/profile",
          "description": "Quickly identify what's slow with WordPress.",
          "homepage": "https://runcommand.io/wp/profile/",
          "extra": {
              "commands": [
                "profile"
              ]
          }
      }
      """

    When I try `wp scaffold package-readme foo`
    Then STDERR should be:
      """
      Error: Missing one or more commands defined in composer.json -> extra -> commands.
      """
    And the return code should be 1

  Scenario: Does not error when commands are specified and present
    Given an empty directory
    When I run `wp scaffold package wp-cli/foo --dir=foo`
    And I try `composer install -d foo`
    And I try `wp scaffold package-readme foo --force`
    Then STDERR should not contain:
      """
      Error: Missing one or more commands defined in composer.json -> extra -> commands.
      """
    And I run `wp package uninstall wp-cli/foo`

  Scenario: README for a bundled command
    Given an empty directory
    And a foo/composer.json file:
      """
      {
          "name": "runcommand/profile",
          "authors": [],
          "minimum-stability": "dev",
          "autoload": {
              "files": [ "command.php" ]
          },
          "require": {
          },
          "require-dev": {
              "wp-cli/wp-cli": "*",
              "wp-cli/wp-cli-tests": "^5.0.0"
          },
          "extra": {
              "bundled": true
          }
      }
      """

    When I run `wp scaffold package-readme foo`
    Then the foo/README.md file should exist
    And the foo/README.md file should contain:
      """
      runcommand/profile
      ==================
      """
    And the foo/README.md file should contain:
      """
      This package is included with WP-CLI itself
      """

  Scenario: README includes command aliases
    Given an empty directory
    And a foo/composer.json file:
      """
      {
          "name": "wp-cli/alias-test",
          "description": "Test package for command aliases",
          "license": "MIT",
          "authors": [],
          "minimum-stability": "dev",
          "autoload": {
              "files": [ "command.php" ]
          },
          "require": {
              "wp-cli/wp-cli": "^3.0"
          },
          "require-dev": {
              "wp-cli/wp-cli-tests": "^5.0.0"
          },
          "extra": {
              "commands": [
                "scaffold post-type"
              ]
          }
      }
      """

    When I run `wp scaffold package-readme foo`
    Then the foo/README.md file should exist
    And the foo/README.md file should contain:
      """
      **Alias:** `cpt`
      """

  Scenario: README correctly indents multi-paragraph parameter descriptions
    Given an empty directory
    And a foo/command.php file:
      """
      <?php
      /**
       * Multi-paragraph test command.
       */
      class Multi_Para_Test_Command {
          /**
           * Test command with a multi-paragraph parameter description.
           *
           * ## OPTIONS
           *
           * [<file>]
           * : Read content from <file>. If this value is present, the
           *     `--content` argument will be ignored.
           *
           *   Passing `-` will cause content to
           *   be read from STDIN.
           *
           * @when before_wp_load
           */
          public function __invoke( $args, $assoc_args ) {}
      }
      WP_CLI::add_command( 'multi-para-test', 'Multi_Para_Test_Command' );
      """
    And a foo/composer.json file:
      """
      {
          "name": "wp-cli/multi-para-test",
          "description": "Test",
          "extra": {
              "commands": ["multi-para-test"]
          }
      }
      """

    When I run `wp --require=foo/command.php scaffold package-readme foo`
    Then the foo/README.md file should exist
    And the contents of the foo/README.md file should match /\t\tRead content from/
    And the contents of the foo/README.md file should match /\t\tPassing/

  Scenario: README correctly indents continuation paragraphs with zero leading spaces
    Given an empty directory
    And a foo/command.php file:
      """
      <?php
      /**
       * Zero-space continuation test command.
       */
      class Zero_Space_Test_Command {
          /**
           * Test command where continuation paragraph has no leading spaces.
           *
           * ## OPTIONS
           *
           * [--extra]
           * : Show extended version information.
           *
           * Note: to retrieve the database revision for an individual subsite,
           * use `wp option get db_version --url=<subsite>`.
           *
           * @when before_wp_load
           */
          public function __invoke( $args, $assoc_args ) {}
      }
      WP_CLI::add_command( 'zero-space-test', 'Zero_Space_Test_Command' );
      """
    And a foo/composer.json file:
      """
      {
          "name": "wp-cli/zero-space-test",
          "description": "Test",
          "extra": {
              "commands": ["zero-space-test"]
          }
      }
      """

    When I run `wp --require=foo/command.php scaffold package-readme foo`
    Then the foo/README.md file should exist
    And the contents of the foo/README.md file should match /\t\tShow extended version information/
    And the contents of the foo/README.md file should match /\t\tNote: to retrieve/

  Scenario: README correctly indents continuation paragraphs with one leading space
    Given an empty directory
    And a foo/command.php file:
      """
      <?php
      /**
       * One-space continuation test command.
       */
      class One_Space_Test_Command {
          /**
           * Test command where continuation paragraph has one leading space.
           *
           * ## OPTIONS
           *
           * [--extra]
           * : Show extended version information.
           *
           *  Note: to retrieve the database revision for an individual subsite,
           *  use `wp option get db_version --url=<subsite>`.
           *
           * @when before_wp_load
           */
          public function __invoke( $args, $assoc_args ) {}
      }
      WP_CLI::add_command( 'one-space-test', 'One_Space_Test_Command' );
      """
    And a foo/composer.json file:
      """
      {
          "name": "wp-cli/one-space-test",
          "description": "Test",
          "extra": {
              "commands": ["one-space-test"]
          }
      }
      """

    When I run `wp --require=foo/command.php scaffold package-readme foo`
    Then the foo/README.md file should exist
    And the contents of the foo/README.md file should match /\t\tShow extended version information/
    And the contents of the foo/README.md file should match /\t\tNote: to retrieve/

  Scenario: Scaffold a README.md and generate a non-MIT license
    Given an empty directory
    And a foo/composer.json file:
      """
      {
          "name": "wp-cli/foo",
          "description": "A test package.",
          "license": "MIT",
          "require": {
              "wp-cli/wp-cli": "^3.0"
          }
      }
      """

    When I run `wp scaffold package-readme foo --license=GPL-2.0-only`
    Then the foo/README.md file should exist
    And the foo/LICENSE file should exist
    And the foo/LICENSE file should contain:
      """
      GNU GENERAL PUBLIC LICENSE
      """
    And the foo/composer.json file should contain:
      """
      "license": "GPL-2.0-only"
      """

  Scenario: Scaffold a README.md with --license=none removes LICENSE and sets proprietary
    Given an empty directory
    And a foo/composer.json file:
      """
      {
          "name": "wp-cli/foo",
          "description": "A test package.",
          "license": "MIT",
          "require": {
              "wp-cli/wp-cli": "^3.0"
          }
      }
      """
    And a foo/LICENSE file:
      """
      Some existing license content.
      """

    When I run `wp scaffold package-readme foo --license=none`
    Then the foo/README.md file should exist
    And the foo/LICENSE file should not exist
    And the foo/composer.json file should contain:
      """
      "license": "proprietary"
      """
