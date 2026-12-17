@jsonlogic-operators
Feature: Evaluator standard JSON Logic operators

  # Thin smoke tests for the standard JSON Logic operators, one or two cases each.
  # Each flag wraps the operator in an if rule that selects the "match" or "no-match" variant,
  # so only the resolved variant value is asserted.
  # Flags are configured in evaluator/flags/jsonlogic-operators-flags.json.

  Background:
    Given an evaluator

  Scenario Outline: Equality operators
    Given a String-flag with key "<key>" and a fallback value "fallback"
    And a context containing a key "x", with type "<type>" and with value "<value>"
    When the flag was evaluated with details
    Then the resolved details value should be "<resolved_value>"

    Examples:
      | key      | type    | value | resolved_value |
      | eq-flag  | Integer | 5     | match          |
      | eq-flag  | Integer | 6     | no-match       |
      | neq-flag | Integer | 6     | match          |
      | neq-flag | Integer | 5     | no-match       |

  Scenario Outline: Comparison operators
    Given a String-flag with key "<key>" and a fallback value "fallback"
    And a context containing a key "x", with type "<type>" and with value "<value>"
    When the flag was evaluated with details
    Then the resolved details value should be "<resolved_value>"

    Examples:
      | key      | type    | value | resolved_value |
      | gt-flag  | Integer | 6     | match          |
      | gt-flag  | Integer | 5     | no-match       |
      | lt-flag  | Integer | 4     | match          |
      | lt-flag  | Integer | 5     | no-match       |
      | gte-flag | Integer | 5     | match          |
      | gte-flag | Integer | 4     | no-match       |
      | lte-flag | Integer | 5     | match          |
      | lte-flag | Integer | 6     | no-match       |

  Scenario Outline: Logic operators
    Given a String-flag with key "<key>" and a fallback value "fallback"
    And a context containing a key "x", with type "<type>" and with value "<value>"
    When the flag was evaluated with details
    Then the resolved details value should be "<resolved_value>"

    Examples:
      | key          | type    | value | resolved_value |
      | and-flag     | Integer | 5     | match          |
      | and-flag     | Integer | 15    | no-match       |
      | or-flag      | Integer | 15    | match          |
      | or-flag      | Integer | 5     | no-match       |
      | not-flag     | Boolean | false | match          |
      | not-flag     | Boolean | true  | no-match       |
      | not-not-flag | Boolean | true  | match          |
      | not-not-flag | Boolean | false | no-match       |

  Scenario Outline: Arithmetic operators
    Given a String-flag with key "<key>" and a fallback value "fallback"
    And a context containing a key "x", with type "<type>" and with value "<value>"
    When the flag was evaluated with details
    Then the resolved details value should be "<resolved_value>"

    Examples:
      | key                      | type    | value | resolved_value |
      | add-flag                 | Integer | 3     | match          |
      | add-flag                 | Integer | 4     | no-match       |
      | sub-flag                 | Integer | 5     | match          |
      | sub-flag                 | Integer | 6     | no-match       |
      | mul-flag                 | Integer | 2     | match          |
      | mul-flag                 | Integer | 3     | no-match       |
      | div-flag                 | Integer | 6     | match          |
      | div-flag                 | Integer | 8     | no-match       |
      | mod-flag                 | Integer | 4     | match          |
      | mod-flag                 | Integer | 5     | no-match       |
      | missing-operand-add-flag | Integer | 0     | match          |
      | missing-operand-add-flag | Integer | 1     | no-match       |
      | missing-operand-sub-flag | Integer | 0     | match          |
      | missing-operand-sub-flag | Integer | 1     | no-match       |

  # A missing or null operand in arithmetic counts as 0, as in the JSON Logic community test suite
  # (json-logic/.github tests/arithmetic, e.g. {"*": ["1", null]} is 0). Evaluation proceeds without an error.
  # Exclude with -t 'not @missing-operand' if the provider leaves this implementation-defined.
  @missing-operand
  Scenario Outline: Arithmetic treats a missing operand as 0
    Given a String-flag with key "<key>" and a fallback value "fallback"
    When the flag was evaluated with details
    Then the resolved details value should be "match"
    And the reason should be "TARGETING_MATCH"

    Examples:
      | key                      |
      | missing-operand-add-flag |
      | missing-operand-sub-flag |

  @missing-operand
  Scenario Outline: Arithmetic treats a null operand as 0
    Given a String-flag with key "<key>" and a fallback value "fallback"
    And a context containing a key "x", with type "Object" and with value "null"
    When the flag was evaluated with details
    Then the resolved details value should be "match"
    And the reason should be "TARGETING_MATCH"

    Examples:
      | key                      |
      | missing-operand-add-flag |
      | missing-operand-sub-flag |

  Scenario Outline: String and array operators
    Given a String-flag with key "<key>" and a fallback value "fallback"
    And a context containing a key "x", with type "<type>" and with value "<value>"
    When the flag was evaluated with details
    Then the resolved details value should be "<resolved_value>"

    Examples:
      | key            | type   | value  | resolved_value |
      | cat-flag       | String | foo    | match          |
      | cat-flag       | String | baz    | no-match       |
      | substr-flag    | String | hello  | match          |
      | substr-flag    | String | world  | no-match       |
      | in-string-flag | String | hello  | match          |
      | in-string-flag | String | world  | no-match       |
      | in-array-flag  | String | green  | match          |
      | in-array-flag  | String | yellow | no-match       |

  Scenario Outline: Control operators
    Given a String-flag with key "<key>" and a fallback value "fallback"
    And a context containing a key "x", with type "<type>" and with value "<value>"
    When the flag was evaluated with details
    Then the resolved details value should be "<resolved_value>"

    Examples:
      | key               | type   | value   | resolved_value |
      | missing-flag      | String | present | no-match       |
      | missing-some-flag | String | present | no-match       |

  Scenario Outline: Control operators without context
    Given a String-flag with key "<key>" and a fallback value "fallback"
    When the flag was evaluated with details
    Then the resolved details value should be "<resolved_value>"

    Examples:
      | key | resolved_value |
      | missing-flag | match |
      | missing-some-flag | match |

  Scenario Outline: Type coercion
    Given a String-flag with key "<key>" and a fallback value "fallback"
    And a context containing a key "x", with type "<type>" and with value "<value>"
    When the flag was evaluated with details
    Then the resolved details value should be "<resolved_value>"

    Examples:
      | key                | type   | value | resolved_value |
      | coerce-eq-flag     | String | 1     | match          |
      | coerce-eq-flag     | String | 2     | no-match       |
      | coerce-gt-flag     | String | 2     | match          |
      | coerce-gt-flag     | String | 0     | no-match       |
      | coerce-truthy-flag | String | hello | match          |
      | coerce-truthy-flag | String |       | no-match       |
      | coerce-plus-flag   | String | 3     | match          |
      | coerce-plus-flag   | String | 4     | no-match       |
