@rpc @in-process @file @targeting
Feature: Targeting rules

  # This test suite contains scenarios to test the json-evaluation of flagd and flag-in-process providers.
  # It's associated with the flags configured in flags/changing-flag.json, flags/zero-flags.json, flags/custom-ops.json, flags/testing-flags.json and evaluator-refs.json.
  # It should be used in conjunction with the suites supplied by the OpenFeature specification.

  Background:
    Given an option "cache" of type "CacheType" with value "disabled"
    And a stable flagd provider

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

  # custom operators
  # @fractional-v1: legacy float-based bucketing (abs(hash) / i32::MAX * 100)
  # @fractional-v2: high-precision integer bucketing ((hash * totalWeight) >> 32)
  @fractional
  Scenario Outline: Fractional operator
    Given a String-flag with key "fractional-flag" and a default value "fallback"
    And a context containing a nested property with outer key "user" and inner key "name", with value "<name>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"

    @fractional-v1
    Examples: v1
      | name  | value    |
      | jack  | spades   |
      | queen | clubs    |
      | ten   | diamonds |
      | nine  | hearts   |
      | 3     | diamonds |

    @fractional-v2
    Examples: v2
      | name  | value    |
      | jack  | hearts   |
      | queen | spades   |
      | ten   | clubs    |
      | nine  | diamonds |
      | 3     | clubs    |

    @fractional-v3
    Examples: v3
      | name  | value    |
      | jack  | diamonds |
      | queen | diamonds |
      | ten   | clubs    |
      | nine  | clubs    |
      | 3     | spades   |

  @fractional
  Scenario Outline: Fractional operator shorthand
    Given a String-flag with key "fractional-flag-shorthand" and a default value "fallback"
    And a context containing a targeting key with value "<targeting key>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"

    @fractional-v1
    Examples: v1
      | targeting key    | value |
      | jon@company.com  | heads |
      | jane@company.com | tails |

    @fractional-v2
    Examples: v2
      | targeting key    | value |
      | jon@company.com  | heads |
      | jane@company.com | tails |

    @fractional-v3
    Examples: v3
      | targeting key    | value |
      | jon@company.com  | tails |
      | jane@company.com | tails |

  @fractional @fractional-v2 @fractional-single-entry
  Scenario: Fractional operator with single entry always resolves to the only variant
    Given a String-flag with key "fractional-single-entry-flag" and a default value "fallback"
    And a context containing a targeting key with value "some-targeting-key"
    When the flag was evaluated with details
    Then the resolved details value should be "single"

  @fractional
  Scenario Outline: Fractional operator with shared seed
    Given a String-flag with key "fractional-flag-A-shared-seed" and a default value "fallback"
    And a context containing a nested property with outer key "user" and inner key "name", with value "<name>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"

    @fractional-v1
    Examples: v1
      | name  | value    |
      | jack  | hearts   |
      | queen | spades   |
      | ten   | hearts   |
      | nine  | diamonds |

    @fractional-v2
    Examples: v2
      | name  | value    |
      | seven | hearts   |
      | eight | diamonds |
      | nine  | clubs    |
      | two   | spades   |

    @fractional-v3
    Examples: v3
      | name  | value    |
      | seven | hearts   |
      | eight | hearts   |
      | nine  | diamonds |
      | two   | diamonds |

  @fractional
  Scenario Outline: Second fractional operator with shared seed
    Given a String-flag with key "fractional-flag-B-shared-seed" and a default value "fallback"
    And a context containing a nested property with outer key "user" and inner key "name", with value "<name>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"

    @fractional-v1
    Examples: v1
      | name  | value           |
      | jack  | ace-of-hearts   |
      | queen | ace-of-spades   |
      | ten   | ace-of-hearts   |
      | nine  | ace-of-diamonds |

    @fractional-v2
    Examples: v2
      | name  | value           |
      | seven | ace-of-hearts   |
      | eight | ace-of-diamonds |
      | nine  | ace-of-clubs    |
      | two   | ace-of-spades   |

    @fractional-v3
    Examples: v3
      | name  | value           |
      | seven | ace-of-hearts   |
      | eight | ace-of-hearts   |
      | nine  | ace-of-diamonds |
      | two   | ace-of-diamonds |

  # Hash edge-case vectors — keys chosen by brute-force search so their
  # MurmurHash3-x86-32 (seed=0) falls at the six critical boundary values.
  # All keys are exact 6-char MurmurHash3-x86-32 (seed=0) preimages found by exhaustive search.
  # ejOoVL → hash=0          EXACT → bv(100)=0  → lower
  # bY9fO- → hash=1          EXACT → bv(100)=0  → lower
  # SI7p-  → hash=2147483647 EXACT i32::MAX     → bv(100)=49 → lower
  # 6LvT0  → hash=2147483648 EXACT i32::MIN u32 → bv(100)=50 → upper
  # ceQdGm → hash=4294967295 EXACT u32::MAX     → bv(100)=99 → upper
  @fractional @fractional-v2
  Scenario Outline: Fractional operator hash edge cases
    Given a String-flag with key "fractional-hash-edge-flag" and a default value "fallback"
    And a context containing a targeting key with value "<key>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    Examples:
      | key    | value |
      | ejOoVL | lower |
      | bY9fO- | lower |
      | SI7p-  | lower |
      | 6LvT0  | upper |
      | ceQdGm | upper |

  # Nested JSON Logic expressions as bucket variant names.
  # Requires providers to support the @fractional-nested feature.
  # Use -t "not @fractional-nested" to exclude during transition.
  @fractional @fractional-nested
  Scenario Outline: Fractional operator with nested if expression as variant name
    # fractional-nested-if-flag: seed=targetingKey, bucket0=[if(tier=="premium","premium","standard"),50], bucket1=["standard",50]
    # jon@company.com bv(100)=36 → bucket0; user1 bv(100)=76 → bucket1
    Given a String-flag with key "fractional-nested-if-flag" and a default value "fallback"
    And a context containing a targeting key with value "<targetingKey>"
    And a context containing a key "tier", with type "String" and with value "<tier>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    Examples:
      | targetingKey    | tier    | value    |
      | jon@company.com | premium | premium  |
      | jon@company.com | basic   | standard |
      | user1           | premium | standard |
      | user1           | basic   | standard |

  @fractional @fractional-nested
  Scenario Outline: Fractional operator with nested var expression as variant name
    # fractional-nested-var-flag: seed=targetingKey, bucket0=[var("color"),50], bucket1=["blue",50]
    # jon@company.com bv(100)=36 → bucket0 (resolves var "color"); user1 bv(100)=76 → bucket1 ("blue")
    Given a String-flag with key "fractional-nested-var-flag" and a default value "fallback"
    And a context containing a targeting key with value "<targetingKey>"
    And a context containing a key "color", with type "String" and with value "<color>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    Examples:
      | targetingKey    | color  | value    |
      | jon@company.com | red    | red      |
      | jon@company.com | green  | green    |
      | user1           | red    | blue     |
      | jon@company.com | yellow | fallback |
      | jon@company.com |        | fallback |

  @fractional @fractional-nested
  Scenario Outline: Fractional operator with nested if expression as weight
    # fractional-nested-weight-flag: seed=targetingKey, bucket0=["red",if(tier=="premium",100,0)], bucket1=["blue",10]
    Given a String-flag with key "fractional-nested-weight-flag" and a default value "fallback"
    And a context containing a targeting key with value "<targetingKey>"
    And a context containing a key "tier", with type "String" and with value "<tier>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    Examples:
      | targetingKey    | tier    | value   |
      | jon@company.com | premium | red     |
      | jon@company.com | basic   | blue    |
      | user1           | premium | red     |
      | user1           | basic   | blue    |

  @fractional @fractional-nested
  Scenario: Fractional as condition
    Given a String-flag with key "fractional-as-condition-flag" and a default value "zero"
    And a context containing a targeting key with value "some-targeting-key"
    When the flag was evaluated with details
    Then the resolved details value should be "hundreds"

  @fractional @fractional-nested
  Scenario: Fractional as condition evaluates false path
    Given a String-flag with key "fractional-as-condition-false-flag" and a default value "zero"
    And a context containing a targeting key with value "some-targeting-key"
    When the flag was evaluated with details
    Then the resolved details value should be "ones"

  # fractional composes like any other operator
  @fractional @fractional-nested @fractional-v3
  Scenario Outline: Fractional with null bucket as whole rule
    Given a String-flag with key "fractional-null-bucket-flag" and a default value "code-default"
    And a context containing a targeting key with value "<targetingKey>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    And the reason should be "<reason>"
    And the error-code should be ""
    Examples:
      | targetingKey | value    | reason          |
      | user2        | fallback | DEFAULT         |
      | user1        | a        | TARGETING_MATCH |

  @fractional @fractional-nested @fractional-v3
  Scenario Outline: Fractional with null bucket as if condition
    Given a String-flag with key "fractional-null-bucket-condition-flag" and a default value "code-default"
    And a context containing a targeting key with value "<targetingKey>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    And the reason should be "TARGETING_MATCH"
    Examples:
      | targetingKey | value |
      | user1        | else  |
      | user2        | then  |

  @fractional @fractional-nested @fractional-v3
  Scenario Outline: Fractional with boolean buckets as whole rule
    Given a String-flag with key "fractional-bool-bucket-flag" and a default value "code-default"
    And a context containing a targeting key with value "<targetingKey>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    And the variant should be "<variant>"
    And the reason should be "TARGETING_MATCH"
    Examples:
      | targetingKey | value | variant |
      | user1        | on    | true    |
      | user2        | off   | false   |

  @fractional @fractional-nested @fractional-v3
  Scenario Outline: Fractional result consumed by another operator
    Given a String-flag with key "fractional-cat-flag" and a default value "code-default"
    And a context containing a targeting key with value "<targetingKey>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    And the reason should be "TARGETING_MATCH"
    Examples:
      | targetingKey | value |
      | user2        | big   |
      | user1        | dig   |

  @fractional @fractional-nested @fractional-v3
  Scenario Outline: Fractional as bucketing input of another fractional
    Given a String-flag with key "fractional-of-fractional-flag" and a default value "code-default"
    And a context containing a targeting key with value "<targetingKey>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    And the reason should be "TARGETING_MATCH"
    Examples:
      | targetingKey | value |
      | user2        | red   |
      | user3        | red   |
      | user1        | blue  |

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
      | version       | value    |
      | 1.0.0         | match    |
      | 1.0.0+other   | match    |
      | 2.0.0         | no-match |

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

  # the weights depend on the cohort, so the bucket is picked deterministically
  @resolve @fractional
  Scenario Outline: Resolve in fractional buckets
    Given a String-flag with key "resolve-fractional-buckets-flag" and a default value "fallback"
    And a context containing a key "cohort", with type "String" and with value "<cohort>"
    When the flag was evaluated with details
    Then the resolved details value should be "<variant>"
    And the variant should be "<variant>"
    And the reason should be "SPLIT"
    Examples:
      | cohort    | variant |
      | treatment | on      |
      | control   | off     |

  @resolve @fractional @metadata
  Scenario Outline: Resolve in fractional buckets adds the bucket details
    Given a String-flag with key "resolve-fractional-buckets-flag" and a default value "fallback"
    And a context containing a key "cohort", with type "String" and with value "<cohort>"
    When the flag was evaluated with details
    Then the resolved metadata should contain
      | key     | metadata_type | value     |
      | details | String        | <details> |
    Examples:
      | cohort    | details   |
      | treatment | treatment |
      | control   | holdback  |

  # the shorthand form buckets by flag key and targeting key; the weights put every key in the "on" bucket
  @resolve @fractional
  Scenario Outline: Resolve in shorthand fractional buckets
    Given a String-flag with key "<key>" and a default value "fallback"
    And a context containing a targeting key with value "some-targeting-key"
    When the flag was evaluated with details
    Then the resolved details value should be "on"
    And the variant should be "on"
    And the reason should be "SPLIT"
    Examples:
      | key                               |
      | resolve-fractional-shorthand-flag |

    @fractional-single-entry
    Examples:
      | key                                  |
      | resolve-fractional-single-entry-flag |

  @resolve @fractional @metadata
  Scenario Outline: Resolve in shorthand fractional buckets adds the bucket details
    Given a String-flag with key "<key>" and a default value "fallback"
    And a context containing a targeting key with value "some-targeting-key"
    When the flag was evaluated with details
    Then the resolved metadata should contain
      | key     | metadata_type | value     |
      | details | String        | <details> |
    Examples:
      | key                               | details   |
      | resolve-fractional-shorthand-flag | on bucket |

    @fractional-single-entry
    Examples:
      | key                                  | details |
      | resolve-fractional-single-entry-flag | only    |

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
    And a context containing a key "pick", with type "Object" and with value "<pick>"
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
    And a context containing a key "pick", with type "Object" and with value "<pick>"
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
    And a context containing a key "time", with type "Integer" and with value "<time>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    Examples:
      | time       | value |
      | 1          | -1    |
      | 4133980802 | 1     |

  Scenario Outline: Targeting by targeting key
    Given a String-flag with key "targeting-key-flag" and a default value "fallback"
    And a context containing a targeting key with value "<targeting key>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    Then the reason should be "<reason>"
    Examples:
      | targeting key                        | value | reason          |
      | 5c3d8535-f81a-4478-a6d3-afaa4d51199e | hit   | TARGETING_MATCH |
      | f20bd32d-703b-48b6-bc8e-79d53c85134a | miss  | DEFAULT         |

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
      | key                          | context_value   |
      | semver-invalid-version-flag  | not-a-version   |
      | semver-invalid-operator-flag | 1.0.0           |

  @operator-errors
  Scenario: fractional operator with missing bucket key falls back to default variant
    Given a String-flag with key "fractional-null-bucket-key-flag" and a default value "wrong"
    When the flag was evaluated with details
    Then the resolved details value should be "fallback"
    And the reason should be "DEFAULT"

  @operator-errors
  Scenario: fractional shorthand with missing targeting key falls back to default variant
    Given a String-flag with key "fractional-flag-shorthand" and a default value "wrong"
    When the flag was evaluated with details
    Then the resolved details value should be "draw"
    And the reason should be "DEFAULT"

  @operator-errors
  Scenario: fractional shorthand with an empty targeting key falls back to default variant
    Given a String-flag with key "fractional-flag-shorthand" and a default value "wrong"
    And a context containing a targeting key with value ""
    When the flag was evaluated with details
    Then the resolved details value should be "draw"
    And the reason should be "DEFAULT"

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

  @operator-errors @fractional
  Scenario: fractional with all-zero bucket weights falls back to default variant
    Given a String-flag with key "fractional-zero-weights-flag" and a default value "wrong"
    And a context containing a targeting key with value "any-user"
    When the flag was evaluated with details
    Then the resolved details value should be "fallback"
    And the reason should be "DEFAULT"

  @operator-errors @fractional
  Scenario: fractional negative bucket weight is clamped to zero
    # ["one", -50] is treated as ["one", 0]; "two" gets 100% of the weight
    Given a String-flag with key "fractional-negative-weight-flag" and a default value "wrong"
    And a context containing a targeting key with value "any-user"
    When the flag was evaluated with details
    Then the resolved details value should be "two"

  @fractional @fractional-v3
  Scenario Outline: Fractional operator with basic types
    Given a String-flag with key "fractional-basic-flag" and a default value "fallback"
    And a context containing a key "hashing_input", with type "<type>" and with value "<hashing_input>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"

    Examples: v3
      | hashing_input | type    | value    |
      | true          | Boolean | bucket5  |
      | false         | Boolean | bucket1  |
      | user1         | String  | bucket22 |
      | user2         | String  | bucket16 |
      | 123           | Integer | bucket20 |
      | 456           | Integer | bucket12 |
      | 1.23          | Float   | bucket14 |
      | 4.56          | Float   | bucket18 |
      | 123           | String  | bucket22 |
      | true          | String  | bucket24 |
      | false         | String  | bucket1  |
      | null          | String  | bucket8  |
      | 1.23          | String  | bucket4  |
      | 0             | Integer | bucket8  |

  @fractional @fractional-v3
  Scenario Outline: Fractional operator with float mapping
    Given a String-flag with key "fractional-basic-flag" and a default value "fallback"
    And a context containing a key "hashing_input", with type "<type>" and with value "<hashing_input>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"

    Examples: v3
      | hashing_input      | type    | value    |
      | 1.0                | Float   | bucket23 |
      | 1                  | Integer | bucket23 |
      | 1.0000000000000001 | Float   | bucket23 |
      | -2.0               | Float   | bucket12 |
      | -2                 | Integer | bucket12 |
      | 9007199254740992.0 | Float   | bucket10 |
      | 9007199254740992   | Integer | bucket10 |

  @fractional @fractional-v3
  Scenario Outline: Fractional operator with zero values
    Given a String-flag with key "fractional-basic-flag" and a default value "fallback"
    And a context containing a key "hashing_input", with type "<type>" and with value "<hashing_input>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"

    Examples: v3
      | hashing_input | type    | value   |
      | 0.0           | Float   | bucket8 |
      | -0.0          | Float   | bucket8 |
      | 0             | Integer | bucket8 |

  @fractional @fractional-v3
  Scenario Outline: Fractional operator with integer limits
    Given a String-flag with key "fractional-basic-flag" and a default value "fallback"
    And a context containing a key "hashing_input", with type "Integer" and with value "<hashing_input>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"

    Examples: v3
      | hashing_input    | value    |
      | 2147483647       | bucket10 |
      | 2147483648       | bucket25 |
      | -2147483648      | bucket8  |
      | -2147483649      | bucket18 |
      | 9007199254740991 | bucket2  |
      | 23               | bucket21 |
      | 24               | bucket11 |
      | 255              | bucket13 |
      | 256              | bucket13 |
      | 65535            | bucket4  |
      | 65536            | bucket11 |
      | 4294967295       | bucket14 |
      | 4294967296       | bucket19 |
      | -24              | bucket4  |
      | -25              | bucket16 |

  @fractional @fractional-v3
  Scenario Outline: Fractional operator with floats limits
    Given a String-flag with key "fractional-basic-flag" and a default value "fallback"
    And a context containing a key "hashing_input", with type "Float" and with value "<hashing_input>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"

    Examples: v3
      | hashing_input              | value    |
      | 1e20                       | bucket19 |
      | -1e20                      | bucket25 |
      | 65504.0                    | bucket16 |
      | -65504.0                   | bucket9  |
      | 0.00006103515625           | bucket22 |
      | 0.000000059604644775390625 | bucket23 |
      | 65505.0                    | bucket17 |
      | -65505.0                   | bucket17 |
      | 3.4028234663852886e+38     | bucket10 |
      | -3.4028234663852886e+38    | bucket3  |
      | 1.1754943508222875e-38     | bucket24 |
      | 3.5e+38                    | bucket1  |
      | -3.5e+38                   | bucket6  |
      | 1.7976931348623157e+308    | bucket17 |
      | -1.7976931348623157e+308   | bucket9  |
      | 2.2250738585072014e-308    | bucket11 |
      | 4.9406564584124654e-324    | bucket2  |
      | -9223372036854775808.0     | bucket3  |
      | 9223372036854775808.0      | bucket16 |
      | 1e19                       | bucket14 |
      | 18446744073709549568.0     | bucket16 |
      | 18446744073709551616.0     | bucket15 |

  @fractional @fractional-v3
  Scenario Outline: Fractional operator with map key ordering
    Given a String-flag with key "fractional-basic-flag" and a default value "fallback"
    And a context containing a key "hashing_input", with type "Object" and with value "<hashing_input>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"

    Examples: v3
      | hashing_input                                    | value    |
      | {"a": 1, "b": 2}                                 | bucket23 |
      | {"b": 2, "a": 1}                                 | bucket23 |
      | {"a": 1, "b": 2, "c": 3}                         | bucket18 |
      | {"c": 3, "a": 1, "b": 2}                         | bucket18 |
      | {"z": 1, "aa": 2}                                | bucket21 |
      | {"aa": 2, "z": 1}                                | bucket21 |
      | {"a": {"b": 1}, "b": 2}                          | bucket9  |
      | {"b": 2, "a": {"b": 1}}                          | bucket9  |
      | {"a": true, "bbb": 1, "c": "text", "dddd": 2.5}  | bucket25 |
      | {"c": "text", "bbb": 1, "a": true, "dddd": 2.5}  | bucket25 |
      | {"aaa": 1, "ÿ": 2}                               | bucket12 |
      | {"ÿ": 2, "aaa": 1}                               | bucket12 |
      | {"": 2, "abc": 1}                                | bucket25 |
      | {"key": -0.0}                                    | bucket10 |
      | {"key": 0}                                       | bucket10 |
      | {"key": 0.0}                                     | bucket10 |
      | {"b": -0.0, "a": {"b": 1}, "c": 0.0}             | bucket8  |
      | {"c": 0.0, "b": -0.0, "a": {"b": 1}}             | bucket8  |
      | {"café": "façade", "b": {"résumé": {"ÿ": true}}} | bucket22 |

  @fractional @fractional-v3
  Scenario Outline: Fractional operator with advanced structures
    Given a String-flag with key "fractional-basic-flag" and a default value "fallback"
    And a context containing a key "hashing_input", with type "Object" and with value "<hashing_input>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"

    Examples: v3
      | hashing_input                                          | value    |
      | {}                                                     | bucket3  |
      | {"a": {} }                                             | bucket20 |
      | {"b": 2, "a": {} }                                     | bucket20 |
      | {"a": {}, "b": {}}                                     | bucket21 |
      | {"a": {}, "b": []}                                     | bucket7  |
      | {"c": 0.0, "a": []}                                    | bucket18 |
      | {"c": 0.0, "b": -0.0, "a": {"b": []}}                  | bucket9  |
      | {"a": [] }                                             | bucket12 |
      | {"a": [1, [], 3], "b": null}                           | bucket3  |
      | {"a": ["a", "b", {}], "b": [1, null, 2]}               | bucket23 |
      | {"a": [1, "two", true, [], null]}                      | bucket23 |
      | {"a": [false, 2.5, ""], "b": [], "c": [{}], "c": null} | bucket15 |
      | {"x": [{"a": 1}, {"b": 2}, {"b": null}]}               | bucket3  |
      | {"x": [{"a": {"b": []}}] }                             | bucket16 |
      | {"x": [{"a": {"b": null}}] }                           | bucket6  |
      | {"x": [{"a": {"b": {}}}] }                             | bucket2  |
      | {"": "", "": [], "": {}, "": null}                     | bucket25 |
      | {"": {"": ""}, "": ["", {"": ""}], "": {"": {"": ""}}} | bucket11 |
      | {"a": [[[[[]]]]] }                                     | bucket15 |
      | {"a": [[[[null]]]] }                                   | bucket7  |
      | {"a": {"b": {"c": {"d": {}}} } }                       | bucket21 |
      | {"a": {"b": {"c": {"d": null}} } }                     | bucket19 |

  @fractional @fractional-v3
  Scenario Outline: Fractional operator with string length boundaries
    Given a String-flag with key "fractional-basic-flag" and a default value "fallback"
    And a context containing a key "hashing_input", with type "String" and with value "<hashing_input>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"

    Examples: v3
      | hashing_input                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          | value    |
      |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        | bucket4  |
      | a                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      | bucket6  |
      | 12345678901234567890123                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                | bucket4  |
      | 123456789012345678901234                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               | bucket14 |
      | aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa  | bucket18 |
      | aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa | bucket7  |

  @fractional @fractional-v3
  Scenario Outline: Valid well-formed UTF-8 String consistency across different languages
    Given a String-flag with key "fractional-basic-flag" and a default value "fallback"
    And a context containing a key "hashing_input", with type "String" and with value "<hashing_input>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"

    Examples: v3
      | hashing_input           | value    |
      | あいうえおかき            | bucket17 |
      | あいうえおかきく           | bucket16 |
      | ééééééééééé             | bucket16 |
      | éééééééééééé            | bucket19 |
      | café façade résumé café | bucket9  |
      | A\u0000B                | bucket15 |
      | e\u0301                 | bucket7  |
      | \uD83D\uDE00            | bucket23 |

  @fractional @fractional-v3
  Scenario Outline: Fractional operator using implicit targeting key
    Given a String-flag with key "fractional-flag-shorthand" and a default value "draw"
    And a context containing a targeting key with value "<targeting_key>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"

    Examples: v3
      | targeting_key | value |
      | user-1        | heads |
      | user-2        | tails |
      | user-3        | heads |

  @fractional @fractional-v3
  Scenario Outline: Fractional operator invalid implicit inputs
    Given a String-flag with key "fractional-flag-shorthand" and a default value "fallback"
    And a context containing a key "<key>", with type "<type>" and with value "<value>"
    When the flag was evaluated with details
    Then the resolved details value should be "draw"
    Then the reason should be "DEFAULT"

    Examples: v3
      | key          | type    | value |
      | irrelevant   | String  | none  |
      | targetingKey | Integer | 12345 |
      | targetingKey | Boolean | true  |
