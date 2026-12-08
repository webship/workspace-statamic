@structure
Feature: The structure of the site
  As an editor of the site
  I want its menu, its topics, its files and its settings to hold what I put in them
  So that every page shows the same site

  Background:
    Given I am a logged in user with the "administrator" user

  Scenario: A link in the main navigation, and out again
    When I open the "Main" navigation
    And I add the link "Webship test link" to "/archive" to the navigation
    And I go to the homepage
    Then the "Main navigation" menu should link "Webship test link" to "/archive"
    When I open the "Main" navigation
    And I remove "Webship test link" from the navigation
    Then the navigation should list "Home", "Topics", "The Archive", "About the Creek"

  Scenario: A topic made and deleted
    When I create the term "Webship test topic" in the "Topics" taxonomy
    Then the site should show "Webship test topic" at "/topics/webship-test-topic"
    When I delete the term "Webship test topic"
    Then the taxonomy should not list the term "Webship test topic"

  Scenario: A file uploaded and deleted
    When I open the "Assets" asset container
    And I upload the asset "webship-test-image.png"
    Then the assets should list "webship-test-image.png"
    When I delete the asset "webship-test-image.png"
    Then the assets should not list "webship-test-image.png"

  Scenario: The site name changed and put back
    When I open the "Settings" globals
    And I set the global "Site Name" to "Webship creek"
    And I go to the homepage
    Then the page title should be "Home — Webship creek"
    When I open the "Settings" globals
    And I set the global "Site Name" to "Starter's Creek"
    Then the global "Site Name" should read "Starter's Creek"
