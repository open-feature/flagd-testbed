@fractional
Feature: Evaluator fractional operator

  # Tests the fractional bucketing operator for consistent user assignment.
  # @fractional-v1: legacy float-based bucketing (abs(hash) / i32::MAX * 100)
  # @fractional-v2: high-precision integer bucketing ((hash * totalWeight) >> 32)

  Background:
    Given an evaluator

  Scenario Outline: Fractional operator
    Given a String-flag with key "fractional-flag" and a fallback value "fallback"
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

  Scenario Outline: Fractional operator shorthand
    Given a String-flag with key "fractional-flag-shorthand" and a fallback value "fallback"
    And a context containing a targeting key with value "<targeting_key>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"

    @fractional-v1
    Examples: v1
      | targeting_key    | value |
      | jon@company.com  | heads |
      | jane@company.com | tails |

    @fractional-v2
    Examples: v2
      | targeting_key    | value |
      | jon@company.com  | heads |
      | jane@company.com | tails |

  Scenario: Fractional operator shorthand with an empty targeting key falls back to the default variant
    Given a String-flag with key "fractional-flag-shorthand" and a fallback value "fallback"
    And a context containing a targeting key with value ""
    When the flag was evaluated with details
    Then the resolved details value should be "draw"
    And the reason should be "DEFAULT"

  Scenario Outline: Fractional operator with shared seed
    Given a String-flag with key "fractional-flag-A-shared-seed" and a fallback value "fallback"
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

  @fractional-v2
  Scenario: Fractional operator with single entry always resolves to the only variant
    Given a String-flag with key "fractional-single-entry-flag" and a fallback value "fallback"
    And a context containing a targeting key with value "some-targeting-key"
    When the flag was evaluated with details
    Then the resolved details value should be "single"

  Scenario Outline: Second fractional operator with shared seed
    Given a String-flag with key "fractional-flag-B-shared-seed" and a fallback value "fallback"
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

  # Hash edge-case vectors — keys chosen by brute-force search so their
  # MurmurHash3-x86-32 (seed=0) falls at the six critical boundary values.
  @fractional-v2
  Scenario Outline: Fractional operator hash edge cases
    Given a String-flag with key "fractional-hash-edge-flag" and a fallback value "fallback"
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

  # Nested JSON Logic expressions as bucket variant names / weights.
  # Requires evaluator implementations to support the @fractional-nested feature.
  # Use -t "not @fractional-nested" to exclude during transition.

  @fractional-nested
  Scenario Outline: Fractional operator with nested if expression as variant name
    # bucket0=[if(tier=="premium","premium","standard"),50], bucket1=["standard",50]
    # jon@company.com bv(100)=36 → bucket0; user1 bv(100)=76 → bucket1
    Given an evaluator
    And a String-flag with key "fractional-nested-if-flag" and a fallback value "fallback"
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

  @fractional-nested
  Scenario Outline: Fractional operator with nested var expression as variant name
    # bucket0=[var("color"),50], bucket1=["blue",50]
    # jon@company.com bv(100)=36 → bucket0 (resolves var "color"); user1 bv(100)=76 → bucket1 ("blue")
    Given an evaluator
    And a String-flag with key "fractional-nested-var-flag" and a fallback value "fallback"
    And a context containing a targeting key with value "<targetingKey>"
    And a context containing a key "color", with type "String" and with value "<color>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    Examples:
      | targetingKey    | color  | value    |
      | jon@company.com | red    | red      |
      | jon@company.com | green  | green    |
      | user1           | red    | blue     |

  @fractional-nested @operator-errors
  Scenario Outline: Fractional operator with nested var that is not a valid variant name returns a general error
    # var("color") resolves to a value that is not a variant of the flag, so evaluation fails with GENERAL.
    # SDK testkits turn this into the fallback value, which hid the error from the assertion.
    Given an evaluator
    And a String-flag with key "fractional-nested-var-flag" and a fallback value "fallback"
    And a context containing a targeting key with value "jon@company.com"
    And a context containing a key "color", with type "String" and with value "<color>"
    When the flag was evaluated with details
    Then the error-code should be "GENERAL"
    Examples:
      | color  |
      | yellow |
      |        |

  @fractional-nested
  Scenario Outline: Fractional operator with nested if expression as weight
    # bucket0=["red",if(tier=="premium",100,0)], bucket1=["blue",10]
    Given an evaluator
    And a String-flag with key "fractional-nested-weight-flag" and a fallback value "fallback"
    And a context containing a targeting key with value "<targetingKey>"
    And a context containing a key "tier", with type "String" and with value "<tier>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    Examples:
      | targetingKey    | tier    | value |
      | jon@company.com | premium | red   |
      | jon@company.com | basic   | blue  |
      | user1           | premium | red   |
      | user1           | basic   | blue  |

  @fractional-nested
  Scenario: Fractional as condition
    Given an evaluator
    And a String-flag with key "fractional-as-condition-flag" and a fallback value "zero"
    And a context containing a targeting key with value "some-targeting-key"
    When the flag was evaluated with details
    Then the resolved details value should be "hundreds"

  @fractional-nested
  Scenario: Fractional as condition evaluates false path
    Given an evaluator
    And a String-flag with key "fractional-as-condition-false-flag" and a fallback value "zero"
    And a context containing a targeting key with value "some-targeting-key"
    When the flag was evaluated with details
    Then the resolved details value should be "ones"

  @operator-errors
  Scenario: fractional operator with missing bucket key falls back to default variant
    Given an evaluator
    And a String-flag with key "fractional-null-bucket-key-flag" and a fallback value "wrong"
    When the flag was evaluated with details
    Then the resolved details value should be "fallback"
    And the reason should be "DEFAULT"

  # Follow-up error scenarios from https://github.com/open-feature/flagd/issues/1874

  @operator-errors
  Scenario: fractional with all-zero bucket weights falls back to default variant
    Given an evaluator
    And a String-flag with key "fractional-zero-weights-flag" and a fallback value "wrong"
    And a context containing a targeting key with value "any-user"
    When the flag was evaluated with details
    Then the resolved details value should be "fallback"
    And the reason should be "DEFAULT"

  @operator-errors
  Scenario: fractional negative bucket weight is clamped to zero
    # ["one", -50] is treated as ["one", 0]; "two" gets 100% of the weight
    Given an evaluator
    And a String-flag with key "fractional-negative-weight-flag" and a fallback value "wrong"
    And a context containing a targeting key with value "any-user"
    When the flag was evaluated with details
    Then the resolved details value should be "two"

  @fractional-nested
  Scenario Outline: Fractional operator with weights computed by arithmetic at the edges of a rollout window
    # linear rollout from the fractional ADR, using a context var instead of $flagd.timestamp so the result is deterministic
    # on=now-1740000000, off=1800000000-now; before the window "on" computes negative and is clamped to 0, after the window "off" is
    Given an evaluator
    And a String-flag with key "fractional-arithmetic-weight-flag" and a fallback value "fallback"
    And a context containing a targeting key with value "<targetingKey>"
    And a context containing a key "now", with type "Integer" and with value "<now>"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    Examples:
      | targetingKey    | now        | value |
      | jon@company.com | 1700000000 | off   |
      | user1           | 1700000000 | off   |
      | jon@company.com | 1850000000 | on    |
      | user1           | 1850000000 | on    |

  @fractional-nested @fractional-v2
  Scenario Outline: Fractional operator with weights computed by arithmetic inside the rollout window
    # halfway through the window both weights compute to 30000000, so the split is 50/50
    Given an evaluator
    And a String-flag with key "fractional-arithmetic-weight-flag" and a fallback value "fallback"
    And a context containing a targeting key with value "<targetingKey>"
    And a context containing a key "now", with type "Integer" and with value "1770000000"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    Examples:
      | targetingKey    | value |
      | jon@company.com | on    |
      | user1           | off   |

  @fractional-nested @fractional-v2
  Scenario Outline: Fractional operator with a weight computed by division is treated like the equivalent integer
    # total/2 evaluates to 50 (a float in some SDKs), so this must bucket exactly like ["on", 50], ["off", 50]
    Given an evaluator
    And a String-flag with key "fractional-float-weight-flag" and a fallback value "fallback"
    And a context containing a targeting key with value "<targetingKey>"
    And a context containing a key "total", with type "Integer" and with value "100"
    When the flag was evaluated with details
    Then the resolved details value should be "<value>"
    Examples:
      | targetingKey    | value |
      | jon@company.com | on    |
      | user1           | off   |

  @fractional-nested
  Scenario: Fractional operator clamps a computed negative weight to zero
    # one = 10 - 60 = -50 is treated as 0; "two" gets 100% of the weight
    Given an evaluator
    And a String-flag with key "fractional-computed-negative-weight-flag" and a fallback value "wrong"
    And a context containing a targeting key with value "any-user"
    And a context containing a key "a", with type "Integer" and with value "10"
    And a context containing a key "b", with type "Integer" and with value "60"
    When the flag was evaluated with details
    Then the resolved details value should be "two"

  @operator-errors @fractional-nested
  Scenario: Fractional operator with every computed weight negative falls back to default variant
    # one = 10 - 60 and two = 0 - 60 are both clamped to 0, so the total weight is 0
    Given an evaluator
    And a String-flag with key "fractional-all-computed-negative-weights-flag" and a fallback value "wrong"
    And a context containing a targeting key with value "any-user"
    And a context containing a key "a", with type "Integer" and with value "10"
    And a context containing a key "b", with type "Integer" and with value "60"
    When the flag was evaluated with details
    Then the resolved details value should be "fallback"
    And the reason should be "DEFAULT"

  @fractional-nested @missing-operand
  Scenario: Fractional operator treats a missing operand of a computed weight as 0
    # b is missing, so one = 10 - 0 = 10 and two = 0 - 0 = 0, exactly as with b = 0; "one" gets 100% of the weight
    Given an evaluator
    And a String-flag with key "fractional-all-computed-negative-weights-flag" and a fallback value "wrong"
    And a context containing a targeting key with value "any-user"
    And a context containing a key "a", with type "Integer" and with value "10"
    When the flag was evaluated with details
    Then the resolved details value should be "one"
    And the reason should be "TARGETING_MATCH"

  @operator-errors @fractional-nested @missing-operand
  Scenario: Fractional operator with every computed weight missing its operands falls back to default variant
    # a and b are missing, so one = 0 - 0 and two = 0 - 0; the total weight is 0
    Given an evaluator
    And a String-flag with key "fractional-all-computed-negative-weights-flag" and a fallback value "wrong"
    And a context containing a targeting key with value "any-user"
    When the flag was evaluated with details
    Then the resolved details value should be "fallback"
    And the reason should be "DEFAULT"
