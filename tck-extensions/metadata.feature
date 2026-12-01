@ext-metadata @in-process @file @metadata
Feature: TCK extension: flag and flag set metadata

  # Ported from gherkin/metadata.feature. The testbed's "a stable flagd provider"
  # becomes the TCK's "a stable provider", and its "a metadata flagd provider" becomes "a stable
  # provider with "metadata" configuration". The scenarios a file resolver cannot serve name a
  # selector flag file and carry @metadata-provider. The @resolve ones serve rule metadata over flag
  # set metadata; the other @resolve scenarios are in targeting.feature. The @metadata-change ones
  # await the TCK's "the change event handler should have been executed" where the testbed said "a
  # change event was fired".

  Scenario: Returns metadata
    Given a stable provider
    And a Boolean-flag with key "metadata-flag" and a default value "true"
    When the flag was evaluated with details
    Then the resolved metadata should contain
      | key     | metadata_type | value |
      | string  | String        | a     |
      | integer | Integer       | 1     |
      | float   | Float         | 1.2   |
      | boolean | Boolean       | true  |

  @metadata-provider
  Scenario: Returns flag set metadata
    Given an option "selector" of type "String" with value "rawflags/selector-flag-combined-metadata.json"
    And a stable provider with "metadata" configuration
    And a Boolean-flag with key "only-set-metadata-flag" and a default value "true"
    When the flag was evaluated with details
    Then the resolved metadata should contain
      | key              | metadata_type | value |
      | string           | String        | b     |
      | integer          | Integer       | 2     |
      | float            | Float         | 2.2   |
      | boolean          | Boolean       | false |
      | flag-set-string  | String        | c     |
      | flag-set-integer | Integer       | 3     |
      | flag-set-float   | Float         | 3.2   |
      | flag-set-boolean | Boolean       | false |

  @metadata-provider
  Scenario: Flag metadata overwrites flag set metadata
    Given an option "selector" of type "String" with value "rawflags/selector-flag-combined-metadata.json"
    And a stable provider with "metadata" configuration
    And a Boolean-flag with key "combined-metadata-flag" and a default value "true"
    When the flag was evaluated with details
    Then the resolved metadata should contain
      | key              | metadata_type | value |
      | string           | String        | a     |
      | integer          | Integer       | 1     |
      | float            | Float         | 1.2   |
      | boolean          | Boolean       | true  |
      | flag-set-string  | String        | c     |
      | flag-set-integer | Integer       | 3     |
      | flag-set-float   | Float         | 3.2   |
      | flag-set-boolean | Boolean       | false |

  # /change bumps the flag set "version" and modifies metadata-change-modified-flag;
  # metadata-change-overriding-flag overrides "version" with its own value and is never modified;
  # metadata-change-inheriting-flag inherits "version", so its effective metadata changes
  @metadata-provider @metadata-change @rpc
  Scenario: Flag set metadata change reports the modified flag
    Given an option "selector" of type "String" with value "rawflags/selector-metadata-change-flags.json"
    And a stable provider with "metadata" configuration
    And a String-flag with key "metadata-change-modified-flag" and a default value "foo"
    And a change event handler
    When the flag was modified
    Then the change event handler should have been executed
    And the flag should be part of the event payload

  @metadata-provider @metadata-change @rpc
  Scenario: Flag set metadata change doesn't report a flag that overrides the changed key
    Given an option "selector" of type "String" with value "rawflags/selector-metadata-change-flags.json"
    And a stable provider with "metadata" configuration
    And a String-flag with key "metadata-change-overriding-flag" and a default value "foo"
    And a change event handler
    When the flag was modified
    Then the change event handler should have been executed
    And the flag should not be part of the event payload

  @metadata-provider @metadata-change @rpc
  Scenario: Flag set metadata change reports a flag that inherits the changed key
    Given an option "selector" of type "String" with value "rawflags/selector-metadata-change-flags.json"
    And a stable provider with "metadata" configuration
    And a String-flag with key "metadata-change-inheriting-flag" and a default value "foo"
    And a change event handler
    When the flag was modified
    Then the change event handler should have been executed
    And the flag should be part of the event payload

  Scenario: Returns no metadata
    Given a Boolean-flag with key "boolean-flag" and a default value "true"
    And a stable provider
    When the flag was evaluated with details
    Then the resolved metadata is empty

  @resolve @metadata-provider
  Scenario: Rule metadata overwrites flag metadata, which overwrites flag set metadata
    Given an option "selector" of type "String" with value "rawflags/selector-resolve-metadata.json"
    And a stable provider with "metadata" configuration
    And a String-flag with key "resolve-metadata-precedence-flag" and a default value "fallback"
    When the flag was evaluated with details
    Then the resolved details value should be "on"
    And the reason should be "ALLOWLIST"
    And the resolved metadata should contain
      | key     | metadata_type | value    |
      | details | String        | rule     |
      | owner   | String        | flag     |
      | team    | String        | flag set |

  # flagSetId and version are reserved for flag set metadata; the computed keys are skipped, the
  # other pairs still apply
  @resolve @metadata-provider
  Scenario: Resolve metadata can't override reserved flag set metadata keys
    Given an option "selector" of type "String" with value "rawflags/selector-resolve-metadata.json"
    And a stable provider with "metadata" configuration
    And a String-flag with key "resolve-reserved-metadata-flag" and a default value "fallback"
    When the flag was evaluated with details
    Then the resolved details value should be "on"
    And the reason should be "TARGETING_MATCH"
    And the resolved metadata should contain
      | key       | metadata_type | value       |
      | flagSetId | String        | resolve-set |
      | version   | String        | 1           |
      | details   | String        | rule        |
