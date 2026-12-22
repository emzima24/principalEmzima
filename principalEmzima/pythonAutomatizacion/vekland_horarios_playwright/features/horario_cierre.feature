# language: en
Feature: Closing time validation on the Schedules screen
    As a user of the Schedules screen
    I want the system to reject a closing time earlier than or equal to the opening time
    So that invalid schedule configurations are not saved

    @bdd @time-coherence
    Scenario Outline: Validate opening and closing time combinations
        Given I am on the schedules page at "http://127.0.0.1:8000/horarios.html"
        And the schedule is reset to the initial values
        When I fill the Opening field with <open_time>
        And I fill the Closing field with <close_time>
        And I submit the schedule form
        Then a validation alert should be displayed saying <message>

        Examples:
            | open_time | close_time | message                                                     |
            | 10:00     | 18:00      | Horario guardado.                                           |
            | 10:00     | 09:00      | La hora de cierre debe ser posterior a la hora de apertura. |
            | 10:21     | 09:59      | La hora de cierre debe ser posterior a la hora de apertura. |
            | 14:31     | 14:32      | Horario guardado.                                           |
            | 22:37     | 09:45      | La hora de cierre debe ser posterior a la hora de apertura. |
            | 11:00     | 10:59      | La hora de cierre debe ser posterior a la hora de apertura. |

    @bdd @persistence
    Scenario Outline: Verify schedule persists after page reload
        Given I am on the schedules page at "http://127.0.0.1:8000/horarios.html"
        And the schedule is reset to the initial values
        When I fill the Opening field with <open_time>
        And I fill the Closing field with <close_time>
        And I submit the schedule form capturing the result
        And I reload the schedules page
        Then the Opening field should have value <expected_open>
        And the Closing field should have value <expected_close>

        Examples:
            | open_time | close_time | expected_open | expected_close |
            | 10:00     | 09:00      | 10:00         | 18:00          |

    @bdd @reset
    Scenario Outline: Verify schedule fields reset to initial values
        Given I am on the schedules page at "http://127.0.0.1:8000/horarios.html"
        When I fill the Opening field with <open_time>
        And I fill the Closing field with <close_time>
        And the schedule is reset to the initial values
        Then the Opening field should have value <expected_open>
        And the Closing field should have value <expected_close>
        And a validation alert should be displayed saying <message>

        Examples:
            | open_time | close_time | expected_open | expected_close | message              |
            | 14:00     | 15:00      | 10:00         | 18:00          | Datos restablecidos. |