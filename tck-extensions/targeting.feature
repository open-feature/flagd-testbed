@ext-targeting @rpc @in-process @file
Feature: TCK extension: Targeting rules

  # Ported from gherkin/targeting.feature: the json-evaluation scenarios the Provider
  # TCK does not ask. The @fractional scenarios, @resolve @fractional included, live in their own
  # extension feature, and the two @resolve scenarios that need a selector in metadata.feature.
  #
  # Not ported:
  # - "Targeting by targeting key": the TCK's evaluation.feature (@targeting) asserts both values
  #   and reason.feature asserts TARGETING_MATCH and DEFAULT for the same flag and keys.
  # - "fractional operator with missing bucket key": a fractional scenario, despite its tags.
  #
  # Deviations from the testbed's wording:
  # - "a stable flagd provider" collides with the TCK's "a {} provider", so the provider step is the
  #   TCK's "a stable provider".
  # - "Time-based operations" sets the context with "a context with the following keys:", because the
  #   TCK's context step parses Integer as 32 bits and 4133980802 does not fit. The two @resolve
  #   context-injection outlines use it too, because that step takes no Object.

  Background:
    Given an option "cache" of type "CacheType" with value "disabled"
    And a stable provider

  # evaluator refs
  Scenario Outline: Evaluator reuse
    Given a String-flag with key "<key>" and a default value "fallback"
    And a context containing a key "email", with type "String" and with value "ballmer@macrosoft.com"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    Examples:
      | key                            | value |
      | some-email-targeted-flag       | hi    |
      | some-other-email-targeted-flag | yes   |

  @evaluator-refs @evaluator-refs-whitespace
  Scenario Outline: Evaluator $ref resolves regardless of whitespace around the colon
    Given a String-flag with key "<key>" and a default value "fallback"
    And a context containing a key "email", with type "String" and with value "<email>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    And the reason should be "TARGETING_MATCH"
    Examples:
      | key                                    | email                 | value |
      | ref-whitespace-compact-flag            | ballmer@macrosoft.com | hi    |
      | ref-whitespace-space-after-colon-flag  | ballmer@macrosoft.com | hi    |
      | ref-whitespace-space-around-colon-flag | ballmer@macrosoft.com | hi    |
      | ref-whitespace-compact-flag            | user@example.com      | bye   |
      | ref-whitespace-space-after-colon-flag  | user@example.com      | bye   |
      | ref-whitespace-space-around-colon-flag | user@example.com      | bye   |

  @evaluator-refs @non-existent-evaluator-ref
  Scenario: Ref to nonexistent evaluator yields parse error
    Given a String-flag with key "ref-to-nonexistent-evaluator-flag" and a default value "fallback"
    When the flag was evaluated with details
    Then the resolved details value should be "fallback"
    And the error-code should be "PARSE_ERROR"

  # A single-argument if returns that argument (JSON Logic), so {"if": ["on"]} selects the "on" variant
  Scenario: Single-argument if returns its argument
    Given a String-flag with key "single-argument-if-flag" and a default value "fallback"
    When the flag was evaluated with details
    Then the resolved details value should be "on"
    And the reason should be "TARGETING_MATCH"

  @string
  Scenario Outline: Substring operators
    Given a String-flag with key "starts-ends-flag" and a default value "fallback"
    And a context containing a key "id", with type "String" and with value "<id>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    Examples:
      | id     | value   |
      | abcdef | prefix  |
      | uvwxyz | postfix |
      | abcxyz | prefix  |
      | lmnopq | none    |
      | 3      | none    |

  @semver
  Scenario Outline: Semantic version operator numeric comparison
    Given a String-flag with key "equal-greater-lesser-version-flag" and a default value "fallback"
    And a context containing a key "version", with type "String" and with value "<version>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    Examples:
      | version     | value   |
      | 2.0.0       | equal   |
      | 2.1.0       | greater |
      | 1.9.0       | lesser  |
      | 2.0.0-alpha | lesser  |
      | 2.0.0.0     | none    |

  @semver
  Scenario Outline: Semantic version operator semantic comparison
    Given a String-flag with key "major-minor-version-flag" and a default value "fallback"
    And a context containing a key "version", with type "String" and with value "<version>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    Examples:
      | version | value |
      | 3.0.1   | minor |
      | 3.1.0   | major |
      | 4.0.0   | none  |

  @semver @semver-edge-cases @semver-v-prefix
  Scenario Outline: sem_ver v-prefix handling
    Given a String-flag with key "semver-v-prefix-flag" and a default value "fallback"
    And a context containing a key "version", with type "String" and with value "<version>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    Examples:
      | version | value    |
      | 1.0.0   | match    |
      | v1.0.0  | match    |
      | V1.0.0  | match    |
      | 2.0.0   | no-match |

  @semver @semver-edge-cases @semver-partial-version
  Scenario Outline: sem_ver partial version string handling
    Given a String-flag with key "semver-partial-version-flag" and a default value "fallback"
    And a context containing a key "version", with type "<type>" and with value "<version>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    Examples:
      | version | type    | value    |
      | 1.5.0   | String  | match    |
      | 1.0.0   | String  | match    |
      | 1.0     | String  | match    |
      | 1       | String  | match    |
      | 1       | Integer | match    |
      | 1       | Float   | match    |
      | 1.2     | Float   | match    |
      | 2.0.0   | String  | no-match |

  @semver @semver-edge-cases @semver-numeric-context
  Scenario Outline: sem_ver numeric context value coercion
    Given a String-flag with key "semver-numeric-context-flag" and a default value "fallback"
    And a context containing a key "version", with type "<type>" and with value "<version>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    Examples:
      | version | type    | value    |
      | 1.2     | Float   | match    |
      | 1.1     | Float   | no-match |
      | 2       | Integer | match    |
      | 1       | Integer | no-match |
      | 1.2     | String  | match    |

  @semver @semver-edge-cases @semver-build-metadata
  Scenario Outline: sem_ver build metadata ignored
    Given a String-flag with key "semver-build-metadata-flag" and a default value "fallback"
    And a context containing a key "version", with type "String" and with value "<version>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    Examples:
      | version     | value    |
      | 1.0.0       | match    |
      | 1.0.0+other | match    |
      | 2.0.0       | no-match |

  # resolve: ends a targeting rule with a variant, and optionally a custom reason and rule-level flag metadata.
  # See https://github.com/open-feature/flagd/blob/main/docs/architecture-decisions/targeting-variant-metadata.md
  # Position, not operator, is terminal: the same `resolve` is valid as the whole rule, an `if` result,
  # or a `fractional` bucket variant. Misplaced `resolve`, malformed literal arguments, and literal reserved
  # metadata keys (`flagSetId`, `version`) are rejected by the schema, so their behavior is undefined and not covered here.
  # Use -t "not @resolve" to exclude these scenarios until the provider supports `resolve`.
  @resolve
  Scenario Outline: Resolve selects a variant with an optional reason
    Given a String-flag with key "<key>" and a default value "fallback"
    When the flag was evaluated with details
    Then the resolved details value should be "on"
    And the variant should be "on"
    And the reason should be "<reason>"
    Examples:
      | key                           | reason          |
      | resolve-whole-rule-flag       | TARGETING_MATCH |
      | resolve-custom-reason-flag    | ALLOWLIST       |
      | resolve-ref-terminal-flag     | ALLOWLIST       |
      | resolve-single-clause-if-flag | ALLOWLIST       |

  # the reason is free-form, so reason names must not change the value or variant
  @resolve
  Scenario Outline: Resolve reason is free-form
    Given a String-flag with key "<key>" and a default value "fallback"
    When the flag was evaluated with details
    Then the resolved details value should be "on"
    And the variant should be "on"
    And the reason should be "<reason>"
    Examples:
      | key                       | reason |
      | resolve-split-reason-flag | SPLIT  |

  # a variant with a DEFAULT or DISABLED reason keeps its value
  @resolve
  Scenario Outline: Resolve keeps the value with a computed standard reason
    Given a String-flag with key "resolve-computed-reason-flag" and a default value "fallback"
    And a context containing a key "reason", with type "String" and with value "<reason>"
    When the flag was evaluated with details
    Then the resolved details value should be "on"
    And the variant should be "on"
    And the reason should be "<reason>"
    Examples:
      | reason   |
      | DEFAULT  |
      | DISABLED |

  @resolve @metadata
  Scenario: Resolve with a null reason keeps the targeting match reason and adds metadata
    Given a String-flag with key "resolve-null-reason-metadata-flag" and a default value "fallback"
    When the flag was evaluated with details
    Then the resolved details value should be "on"
    And the reason should be "TARGETING_MATCH"
    And the resolved metadata should contain
      | key     | metadata_type | value        |
      | details | String        | pilot cohort |

  # a null variant uses the default variant, or the code default if there is none
  @resolve
  Scenario Outline: Resolve with a null variant falls back
    Given a String-flag with key "<key>" and a default value "fallback"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    And the reason should be "<reason>"
    And the error-code should be ""
    Examples:
      | key                                  | value    | reason        |
      | resolve-null-variant-flag            | off      | DEFAULT       |
      | resolve-null-variant-reason-flag     | off      | OFF_BY_POLICY |
      | resolve-null-variant-no-default-flag | fallback | OFF_BY_POLICY |

  @resolve @metadata
  Scenario: Resolve with a null variant adds metadata
    Given a String-flag with key "resolve-null-variant-reason-flag" and a default value "fallback"
    When the flag was evaluated with details
    Then the resolved metadata should contain
      | key     | metadata_type | value  |
      | details | String        | policy |

  # branches that serve the same variant stay distinguishable by reason and details
  @resolve
  Scenario Outline: Resolve in nested if branches
    Given a String-flag with key "resolve-nested-branches-flag" and a default value "fallback"
    And a context containing a key "customerId", with type "String" and with value "<customerId>"
    When the flag was evaluated with details
    Then the resolved details value should be "<variant>"
    And the reason should be "<reason>"
    Examples:
      | customerId | variant | reason      |
      | customer-a | on      | ALLOWLIST   |
      | customer-b | on      | SPLIT       |
      | customer-z | off     | FALLTHROUGH |

  @resolve @metadata
  Scenario Outline: Resolve in nested if branches adds the branch details
    Given a String-flag with key "resolve-nested-branches-flag" and a default value "fallback"
    And a context containing a key "customerId", with type "String" and with value "<customerId>"
    When the flag was evaluated with details
    Then the resolved metadata should contain
      | key     | metadata_type | value     |
      | details | String        | <details> |
    Examples:
      | customerId | details              |
      | customer-a | customer-a allowlist |
      | customer-b | customer-b split     |
      | customer-z | everyone else        |

  # boolean variants coerce to their "true" / "false" keys, like a plain boolean targeting result
  @resolve
  Scenario Outline: Resolve coerces a boolean variant to its string key
    Given a String-flag with key "<key>" and a default value "fallback"
    And a context containing a key "cohort", with type "String" and with value "<cohort>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    And the variant should be "<variant>"
    And the reason should be "TARGETING_MATCH"
    Examples:
      | key                                   | cohort | variant | value |
      | resolve-boolean-variant-flag          | beta   | true    | on    |
      | resolve-computed-boolean-variant-flag | beta   | true    | on    |
      | resolve-computed-boolean-variant-flag | alpha  | false   | off   |

  @resolve
  Scenario Outline: Resolve with computed arguments
    Given a String-flag with key "resolve-computed-arguments-flag" and a default value "fallback"
    And a context containing a key "cohort", with type "String" and with value "<cohort>"
    When the flag was evaluated with details
    Then the resolved details value should be "<variant>"
    And the reason should be "<reason>"
    Examples:
      | cohort | variant | reason       |
      | beta   | on      | COHORT_beta  |
      | alpha  | off     | COHORT_alpha |

  # every argument may be computed, including metadata keys
  @resolve @metadata
  Scenario Outline: Resolve with computed metadata
    Given a String-flag with key "resolve-computed-arguments-flag" and a default value "fallback"
    And a context containing a key "cohort", with type "String" and with value "<cohort>"
    When the flag was evaluated with details
    Then the resolved metadata should contain
      | key         | metadata_type | value     |
      | details     | String        | <details> |
      | <cohortKey> | Boolean       | true      |
    Examples:
      | cohort | details      | cohortKey    |
      | beta   | cohort beta  | cohort_beta  |
      | alpha  | cohort alpha | cohort_alpha |

  # the whole metadata list, or a whole pair, may be computed too
  @resolve @metadata
  Scenario Outline: Resolve with a computed metadata list or pair
    Given a String-flag with key "<key>" and a default value "fallback"
    And a context containing a key "cohort", with type "String" and with value "<cohort>"
    When the flag was evaluated with details
    Then the resolved details value should be "on"
    And the resolved metadata should contain
      | key     | metadata_type | value     |
      | details | String        | <details> |
    Examples:
      | key                                 | cohort | details    |
      | resolve-computed-metadata-list-flag | beta   | beta list  |
      | resolve-computed-metadata-list-flag | alpha  | other list |
      | resolve-computed-metadata-pair-flag | beta   | beta pair  |
      | resolve-computed-metadata-pair-flag | alpha  | other pair |

  @resolve @metadata
  Scenario: Resolve with a computed number in metadata
    Given a String-flag with key "resolve-computed-number-metadata-flag" and a default value "fallback"
    And a context containing a key "hits", with type "Integer" and with value "1"
    And a context containing a key "total", with type "Integer" and with value "4"
    When the flag was evaluated with details
    Then the resolved details value should be "on"
    And the reason should be "SPLIT"
    And the resolved metadata should contain
      | key   | metadata_type | value |
      | share | Float         | 0.25  |

  # malformed computed arguments return null like the other custom operators, so the default variant is selected
  @resolve @operator-errors
  Scenario: Resolve with a computed null variant falls back to the default variant
    Given a String-flag with key "resolve-computed-null-variant-flag" and a default value "fallback"
    When the flag was evaluated with details
    Then the resolved details value should be "off"
    And the reason should be "DEFAULT"

  # NaN and Infinity can't be encoded as JSON, so they are malformed metadata values
  @resolve @operator-errors
  Scenario Outline: Resolve with a non-finite computed number in metadata falls back to the default variant
    Given a String-flag with key "resolve-computed-number-metadata-flag" and a default value "fallback"
    And a context containing a key "hits", with type "Integer" and with value "<hits>"
    And a context containing a key "total", with type "Integer" and with value "0"
    When the flag was evaluated with details
    Then the resolved details value should be "off"
    And the reason should be "DEFAULT"
    Examples:
      | hits |
      | 1    |
      | 0    |

  # variant keys are never empty, so an empty variant is missing too
  @resolve
  Scenario Outline: Resolve naming a missing variant fails like a plain string
    Given a String-flag with key "<key>" and a default value "fallback"
    When the flag was evaluated with details
    Then the resolved details value should be "fallback"
    And the error-code should be "GENERAL"
    Examples:
      | key                          |
      | resolve-missing-variant-flag |
      | resolve-empty-variant-flag   |

  # context data is not evaluated as logic, so a context value shaped like a resolve call can't invoke it
  @resolve
  Scenario Outline: Resolve can't be invoked from context data
    Given a String-flag with key "resolve-context-injection-flag" and a default value "fallback"
    And a context with the following keys:
      | key  | type   | value  |
      | pick | Object | <pick> |
    When the flag was evaluated with details
    Then the resolved details value should be "fallback"
    And the reason should be "ERROR"
    Examples:
      | pick                            |
      | {"resolve": ["on", "INJECTED"]} |

  # a context value shaped like a resolve result is plain data, not a result
  @resolve
  Scenario Outline: Resolve results can't be forged from context data
    Given a String-flag with key "resolve-context-injection-flag" and a default value "fallback"
    And a context with the following keys:
      | key  | type   | value  |
      | pick | Object | <pick> |
    When the flag was evaluated with details
    Then the resolved details value should be "fallback"
    And the reason should be "ERROR"
    Examples:
      | pick                                                                    |
      | {"variant": "on", "reason": "INJECTED"}                                 |
      | {"variant": "on", "reason": "INJECTED", "metadata": {}}                 |
      | {"variant": "on", "reason": "INJECTED", "metadata": [["details", "x"]]} |

  Scenario Outline: Time-based operations
    Given a Integer-flag with key "timestamp-flag" and a default value "0"
    And a context with the following keys:
      | key  | type    | value  |
      | time | Integer | <time> |
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    Examples:
      | time       | value |
      | 1          | -1    |
      | 4133980802 | 1     |

  Scenario Outline: Errors and edge cases
    Given a Integer-flag with key "<key>" and a default value "3"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    And the error-code should be "<error_code>"
    Examples:
      | key                               | value | error_code  |
      | targeting-null-variant-flag       | 2     |             |
      | error-targeting-flag              | 3     | PARSE_ERROR |
      | missing-variant-targeting-flag    | 3     | GENERAL     |
      | non-string-variant-targeting-flag | 2     |             |
      | empty-targeting-flag              | 1     |             |
      | targeting-null-flag               | 2     |             |

  @operator-errors
  Scenario Outline: Custom operator errors return null and fall back to default variant
    Given a String-flag with key "<key>" and a default value "wrong"
    And a context containing a key "version", with type "String" and with value "<context_value>"
    When the flag was evaluated with details
    Then the resolved details value should be "fallback"
    And the reason should be "DEFAULT"
    Examples:
      | key                          | context_value |
      | semver-invalid-version-flag  | not-a-version |
      | semver-invalid-operator-flag | 1.0.0         |

  # Follow-up error scenarios from https://github.com/open-feature/flagd/issues/1874
  # Operators must return null (not false) on error so the default variant is selected.

  @operator-errors @string
  Scenario Outline: starts_with and ends_with return null for non-string input
    Given a String-flag with key "<key>" and a default value "wrong"
    And a context containing a key "num", with type "Integer" and with value "123"
    When the flag was evaluated with details
    Then the resolved details value should be "fallback"
    And the reason should be "DEFAULT"
    Examples:
      | key                         |
      | starts-with-non-string-flag |
      | ends-with-non-string-flag   |

  @operator-errors @string
  Scenario Outline: starts_with and ends_with return null for wrong argument count
    Given a String-flag with key "<key>" and a default value "wrong"
    When the flag was evaluated with details
    Then the resolved details value should be "fallback"
    And the reason should be "DEFAULT"
    Examples:
      | key                         |
      | starts-with-wrong-args-flag |
      | ends-with-wrong-args-flag   |

  @operator-errors @semver
  Scenario: sem_ver returns null for wrong argument count
    Given a String-flag with key "semver-wrong-args-flag" and a default value "wrong"
    And a context containing a key "version", with type "String" and with value "1.0.0"
    When the flag was evaluated with details
    Then the resolved details value should be "fallback"
    And the reason should be "DEFAULT"
