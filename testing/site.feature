@site
Feature: The site answers and its account works
  A first feature of a Statamic site of the Webship Workspace, placed by the testing setup: the front end answers,
  the default account signs in to the Control Panel, and the sample entry's blocks are there. It passes on a site
  built with --install --add-users --sample-data; add your own features beside it.

  # The account is the default one (cmd-tools-add-users.sh <project> statamic); a scenario logs in by a handle of the
  # users registry in cucumber.js, so no password is written here.

  @critical
  Scenario: The home page and its menu
    Given I am not logged in
    When I go to the homepage
    Then the "Main navigation" menu should link "Topics" to "/topics"
    And the page should link to the entry "Field notes"

  @critical
  Scenario: The super user signs in to the Control Panel
    Given I am a logged in user with the "administrator" user
    Then I should be logged in with the "administrator" user

  Scenario: The sample entry's blocks
    Given I am a logged in user with the "administrator" user
    When I open the "Blog" collection
    And I edit the entry "Field notes"
    Then the field "Sections" should have the set "Text block" with "Heading" reading "What the water said"
    And the field "Sections" should have the set "Call to action" with "Link" reading "/archive"
