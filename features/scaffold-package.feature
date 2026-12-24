Feature: Scaffold WP-CLI commands

  Scenario: Scaffold a WP-CLI command without tests
    Given an empty directory

    When I run `wp package path`
    Then save STDOUT as {PACKAGE_PATH}

    When I run `wp scaffold package wp-cli/foo --skip-tests`
    Then STDOUT should contain:
      """
      Success: Created package files
      """
    And the {PACKAGE_PATH}/local/wp-cli/foo/.gitignore file should exist
    And the {PACKAGE_PATH}/local/wp-cli/foo/.editorconfig file should exist
    And the {PACKAGE_PATH}/local/wp-cli/foo/.distignore file should exist
    And the {PACKAGE_PATH}/local/wp-cli/foo/.distignore file should contain:
      """
      .gitignore
      """
    And the {PACKAGE_PATH}/local/wp-cli/foo/phpcs.xml.dist file should exist
    And the {PACKAGE_PATH}/local/wp-cli/foo/phpcs.xml.dist file should contain:
      """
      WP_CLI_CS
      """
    And the {PACKAGE_PATH}/local/wp-cli/foo/phpcs.xml.dist file should contain:
      """
      wpcli_foo
      """
    And the {PACKAGE_PATH}/local/wp-cli/foo/composer.json file should exist
    And the {PACKAGE_PATH}/local/wp-cli/foo/composer.json file should contain:
      """
      "type": "wp-cli-package",
      """
    And the {PACKAGE_PATH}/local/wp-cli/foo/composer.json file should contain:
      """
      "homepage": "https://github.com/wp-cli/foo",
      """
    And the {PACKAGE_PATH}/local/wp-cli/foo/composer.json file should contain:
      """
      "license": "MIT",
      """
    And the {PACKAGE_PATH}/local/wp-cli/foo/composer.json file should contain:
      """
          "require": {
              "wp-cli/wp-cli": "^3.0"
          },
      """
    And the {PACKAGE_PATH}/local/wp-cli/foo/hello-world-command.php file should exist
    And the {PACKAGE_PATH}/local/wp-cli/foo/CONTRIBUTING.md file should exist
    And the {PACKAGE_PATH}/local/wp-cli/foo/CONTRIBUTING.md file should contain:
      """
      Contributing
      """
    And the {PACKAGE_PATH}/local/wp-cli/foo/LICENSE file should exist
    And the {PACKAGE_PATH}/local/wp-cli/foo/LICENSE file should contain:
      """
      MIT License
      """
    And the {PACKAGE_PATH}/local/wp-cli/foo/LICENSE file should contain:
      """
      wp-cli/foo
      """
    And the {PACKAGE_PATH}/local/wp-cli/foo/wp-cli.yml file should exist
    And the {PACKAGE_PATH}/local/wp-cli/foo/.github/workflows/testing.yml file should not exist
    And the {PACKAGE_PATH}/local/wp-cli/foo/.github/PULL_REQUEST_TEMPLATE file should exist
    And the {PACKAGE_PATH}/local/wp-cli/foo/.github/ISSUE_TEMPLATE file should exist
    And the {PACKAGE_PATH}/local/wp-cli/foo/.github/ISSUE_TEMPLATE file should contain:
      """
      For support resources and next steps, see the WP-CLI Support page: https://make.wordpress.org/cli/handbook/support/
      """

    When I run `wp hello-world`
    Then STDOUT should be:
      """
      Success: Hello World!
      """

    When I run `composer -q -n --working-dir={PACKAGE_PATH}/local/wp-cli/foo/ install`
    And I run `wp --require={PACKAGE_PATH}/local/wp-cli/foo/hello-world-command.php hello-world`
    Then STDOUT should be:
      """
      Success: Hello World!
      """

    When I run `cat {PACKAGE_PATH}/local/wp-cli/foo/wp-cli.yml`
    Then STDOUT should contain:
      """
      require:
        - hello-world-command.php
      """

    When I run `cat {PACKAGE_PATH}/local/wp-cli/foo/.gitignore`
    Then STDOUT should contain:
      """
      .DS_Store
      """

    When I run `cat {PACKAGE_PATH}/local/wp-cli/foo/.editorconfig`
    Then STDOUT should contain:
      """
      This file is for unifying the coding style for different editors and IDEs
      """

    When I run `wp package uninstall wp-cli/foo`
    Then STDOUT should contain:
      """
      Success: Uninstalled package.
      """

  Scenario: Scaffold a WP-CLI command without using --require
    Given an empty directory

    When I run `wp scaffold package wp-cli/without-require --skip-tests`
    Then STDOUT should contain:
      """
      Success: Created package files
      """

    When I run `wp hello-world`
    Then STDOUT should be:
      """
      Success: Hello World!
      """

    When I run `wp package uninstall wp-cli/without-require`
    Then STDOUT should contain:
      """
      Success: Uninstalled package.
      """

  Scenario: Scaffold a package with an invalid name
    Given an empty directory

    When I try `wp scaffold package foo`
    Then STDERR should be:
      """
      Error: 'foo' is an invalid package name. Package scaffold expects '<author>/<package>'.
      """
    And the return code should be 1

  Scenario: Scaffold a WP-CLI command to a custom directory
    Given an empty directory

    When I run `wp scaffold package wp-cli/custom-directory --dir=custom-directory --skip-tests`
    Then STDOUT should contain:
      """
      Success: Created package files
      """
    And the custom-directory/.gitignore file should exist
    And the custom-directory/.editorconfig file should exist
    And the custom-directory/phpcs.xml.dist file should exist
    And the custom-directory/composer.json file should exist
    And the custom-directory/LICENSE file should exist
    And the custom-directory/hello-world-command.php file should exist
    And the custom-directory/wp-cli.yml file should exist
    And the custom-directory/.github/workflows/testing.yml file should not exist

    When I run `composer -q -n --working-dir=custom-directory/ install`
    And I run `wp --require=custom-directory/hello-world-command.php hello-world`
    Then STDOUT should be:
      """
      Success: Hello World!
      """
    When I run `wp package uninstall wp-cli/custom-directory`
    Then STDOUT should contain:
      """
      Success: Uninstalled package.
      """

  Scenario: Attempt to scaffold the same package twice
    Given an empty directory
    And a session file:
      """
      s
      s
      s
      s
      s
      s
      s
      s
      s
      s
      s
      """

    When I try `wp scaffold package wp-cli/same-package --skip-tests --skip-github`
    Then STDOUT should contain:
      """
      Success: Created package files
      """

    When I try `wp scaffold package wp-cli/same-package --skip-tests --skip-github < session`
    And STDERR should contain:
      """
      Warning: File already exists
      """
    Then STDOUT should contain:
      """
      All package files were skipped
      """
    And the return code should be 0

    When I try `wp package uninstall wp-cli/same-package`
    Then STDOUT should contain:
      """
      Success: Uninstalled package.
      """

  Scenario: Scaffold a WP-CLI command with tests
    Given an empty directory

    When I run `wp package path`
    Then save STDOUT as {PACKAGE_PATH}

    When I run `wp scaffold package wp-cli/with-tests`
    Then STDOUT should contain:
      """
      Success: Created package files
      """
    And the {PACKAGE_PATH}/local/wp-cli/with-tests/.gitignore file should exist
    And the {PACKAGE_PATH}/local/wp-cli/with-tests/.editorconfig file should exist
    And the {PACKAGE_PATH}/local/wp-cli/with-tests/phpcs.xml.dist file should exist
    And the {PACKAGE_PATH}/local/wp-cli/with-tests/composer.json file should exist
    And the {PACKAGE_PATH}/local/wp-cli/with-tests/hello-world-command.php file should exist
    And the {PACKAGE_PATH}/local/wp-cli/with-tests/wp-cli.yml file should exist
    And the {PACKAGE_PATH}/local/wp-cli/with-tests/.github/workflows/testing.yml file should exist
    And the {PACKAGE_PATH}/local/wp-cli/with-tests/.travis.yml file should not exist

    When I run `composer -q -n --working-dir={PACKAGE_PATH}/local/wp-cli/with-tests/ install`
    And I run `wp --require={PACKAGE_PATH}/local/wp-cli/with-tests/hello-world-command.php hello-world`
    Then STDOUT should be:
      """
      Success: Hello World!
      """
    When I run `wp package uninstall wp-cli/with-tests`
    Then STDOUT should contain:
      """
      Success: Uninstalled package.
      """

  Scenario: Scaffold a command with a custom homepage
    Given an empty directory

    When I run `wp package path`
    Then save STDOUT as {PACKAGE_PATH}

    When I run `wp scaffold package wp-cli/bar --homepage='http://apple.com'`
    Then STDOUT should contain:
      """
      Success: Created package files
      """
    And the {PACKAGE_PATH}/local/wp-cli/bar/composer.json file should exist
    And the {PACKAGE_PATH}/local/wp-cli/bar/composer.json file should contain:
      """
      "homepage": "http://apple.com",
      """
    When I run `wp package uninstall wp-cli/bar`
    Then STDOUT should contain:
      """
      Success: Uninstalled package.
      """

  Scenario: Use tilde for HOME in package directory path
    Given an empty directory

    When I run `HOME={RUN_DIR} wp scaffold package bar/foo --dir=~/foo --force --skip-tests --skip-readme`
    Then STDOUT should contain:
      """
      Success: Package installed.
      """
    And the {RUN_DIR}/foo directory should exist

  Scenario: Scaffold a package but skip installation and GitHub templates
    Given an empty directory

    When I run `wp package path`
    Then save STDOUT as {PACKAGE_PATH}

    When I run `wp scaffold package wp-cli/foo --skip-install --skip-github`
    Then STDOUT should contain:
      """
      Success: Created package files
      """
    And STDOUT should not contain:
      """
      Installing package
      """
    And the {PACKAGE_PATH}/local/wp-cli/foo/.gitignore file should exist
    And the {PACKAGE_PATH}/local/wp-cli/foo/phpcs.xml.dist file should exist
    And the {PACKAGE_PATH}/local/wp-cli/foo/.github/PULL_REQUEST_TEMPLATE file should not exist
    And the {PACKAGE_PATH}/local/wp-cli/foo/.github/ISSUE_TEMPLATE file should not exist

  Scenario: Scaffolded package includes autoloader documentation
    Given an empty directory

    When I run `wp package path`
    Then save STDOUT as {PACKAGE_PATH}

    When I run `wp scaffold package wp-cli/foo --skip-tests --skip-readme --skip-github --skip-install`
    Then STDOUT should contain:
      """
      Success: Created package files
      """
    And STDOUT should contain:
      """
      Next steps:
      """
    And STDOUT should contain:
      """
      composer dump-autoload
      """

    When I run `cat {PACKAGE_PATH}/local/wp-cli/foo/src/HelloWorldCommand.php`
    Then STDOUT should contain:
      """
      IMPORTANT: After modifying this file or adding new command classes, you need to
      """
    And STDOUT should contain:
      """
      composer dump-autoload --working-dir=$(wp package path)
      """
    And STDOUT should contain:
      """
      https://getcomposer.org/doc/01-basic-usage.md#autoloading
      """

  Scenario: Scaffold a WP-CLI package with Apache-2.0 license
    Given an empty directory

    When I run `wp package path`
    Then save STDOUT as {PACKAGE_PATH}

    When I run `wp scaffold package wp-cli/apache-pkg --skip-tests --skip-github --skip-install --skip-readme --license=Apache-2.0`
    Then STDOUT should contain:
      """
      Success: Created package files
      """
    And the {PACKAGE_PATH}/local/wp-cli/apache-pkg/LICENSE file should exist
    And the {PACKAGE_PATH}/local/wp-cli/apache-pkg/LICENSE file should contain:
      """
      Apache License
      """
    And the {PACKAGE_PATH}/local/wp-cli/apache-pkg/composer.json file should contain:
      """
      "license": "Apache-2.0",
      """

  Scenario: Scaffold a WP-CLI package with no license
    Given an empty directory

    When I run `wp package path`
    Then save STDOUT as {PACKAGE_PATH}

    When I run `wp scaffold package wp-cli/no-license --skip-tests --skip-github --skip-install --skip-readme --license=none`
    Then STDOUT should contain:
      """
      Success: Created package files
      """
    And the {PACKAGE_PATH}/local/wp-cli/no-license/LICENSE file should not exist
    And the {PACKAGE_PATH}/local/wp-cli/no-license/composer.json file should contain:
      """
      "license": "proprietary",
      """
