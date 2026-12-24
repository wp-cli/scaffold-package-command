Feature: Scaffold the test suite for an existing package

  Background:
    Given a WP install
    And a community-command/command.php file:
      """
      <?php
      """
    And a community-command/composer.json file:
      """
      {
        "name": "wp-cli/community-command",
        "description": "A demo community command.",
        "license": "MIT",
        "minimum-stability": "dev",
        "require": {
        },
        "autoload": {
          "files": [ "dictator.php" ]
        }
      }
      """

  Scenario: Fails when invalid directory provided
    Given an empty directory

    When I try `wp scaffold package-tests bar`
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

    When I try `wp scaffold package-tests baz`
    Then the baz directory should exist
    But the baz/features directory should not exist
    And STDERR should be:
      """
      Error: Invalid package directory. composer.json file must be present.
      """
    And the return code should be 1

  Scenario: Scaffold package tests
    Given a invalid-command/command.php file:
      """
      <?php
      """

    When I run `wp scaffold package-tests community-command`
    Then STDOUT should not be empty
    And the community-command/.github/workflows/testing.yml file should exist
    And the community-command/features directory should contain:
      """
      load-wp-cli.feature
      """

    When I try `wp scaffold package-tests invalid-command`
    Then STDERR should be:
      """
      Error: Invalid package directory. composer.json file must be present.
      """
    And the return code should be 1

  Scenario: Scaffolds GitHub Actions configuration file by default
    When I run `wp scaffold package-tests community-command`
    Then STDOUT should not be empty
    And the community-command/.github/workflows/testing.yml file should exist
    And the community-command/.github/workflows/testing.yml file should contain:
      """
      composer phpunit
      """
    And the community-command/.github/workflows/testing.yml file should contain:
      """
      composer behat
      """
    And the community-command/.github/workflows/testing.yml file should contain:
      """
      actions/checkout
      """
    And the community-command/.travis.yml file should not exist
    And the community-command/.circleci/config.yml file should not exist

  Scenario: Scaffolds CircleCI configuration file with argument
    When I run `wp scaffold package-tests community-command --ci=circle`
    Then STDOUT should not be empty
    And the community-command/.circleci/config.yml file should exist
    And the community-command/.circleci/config.yml file should contain:
      """
      composer prepare-tests
      """
    And the community-command/.circleci/config.yml file should contain:
      """
      composer test
      """
    And the community-command/.github/workflows/testing.yml file should not exist
    And the community-command/.travis.yml file should not exist

  Scenario: Scaffolds Travis CI configuration file with argument
    When I run `wp scaffold package-tests community-command --ci=travis`
    Then STDOUT should not be empty
    And the community-command/.travis.yml file should exist
    And the community-command/.travis.yml file should contain:
      """
      - composer prepare-tests
      """
    And the community-command/.travis.yml file should contain:
      """
      - composer behat
      """
    And the community-command/.github/workflows/testing.yml file should not exist
    And the community-command/.circleci/config.yml file should not exist

  Scenario: Scaffolds GitHub Actions configuration file with argument
    When I run `wp scaffold package-tests community-command --ci=github`
    Then STDOUT should not be empty
    And the community-command/.github/workflows/testing.yml file should exist
    And the community-command/.github/workflows/testing.yml file should contain:
      """
      composer phpunit
      """
    And the community-command/.github/workflows/testing.yml file should contain:
      """
      composer behat
      """
    And the community-command/.github/workflows/testing.yml file should contain:
      """
      actions/checkout
      """
    And the community-command/.travis.yml file should not exist
    And the community-command/.circleci/config.yml file should not exist

  Scenario: Don't scaffold features/load-wp-cli.feature when a feature file already exists
    When I run `wp scaffold package-tests community-command`
    And I run `mv community-command/features/load-wp-cli.feature community-command/features/command.feature`
    Then the community-command/features/load-wp-cli.feature file should not exist
    And the community-command/features/command.feature file should exist

    When I try `wp scaffold package-tests community-command --force`
    Then the community-command/features/load-wp-cli.feature file should not exist
    And the community-command/features/command.feature file should exist
    And STDERR should contain:
      """
      Warning: File already exists
      """
    And the return code should be 0
