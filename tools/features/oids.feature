Feature: Object identifiers in schema fragments

  Scenario Outline: OID-keyed maps enforce simple OIDs and validate their values
    Given the "<schema>" schema
    And a map value:
      """json
      <value>
      """
    Then these keys have the expected validity:
      | key                              | valid |
      | stream                           | false |
      | 1name                            | false |
      | aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa | false |
      | streaming                        | true  |
      | Stream                           | true  |
      | aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa  | true  |
    And the map rejects this value for a valid key:
      """json
      <invalid_value>
      """

    Examples:
      | schema         | value                    | invalid_value |
      | param_map      | {}                       | 42            |
      | command_map    | {"response": false}      | {}            |
      | constraint_map | {"type": "UNDEFINED"}    | {}            |
      | menu_groups    | {"name": {}, "order": 0} | {}            |
      | menus          | {}                       | 42            |
      | struct_fields  | {"int32_value": 1}       | {}            |

  Scenario Outline: Simple and fully qualified OIDs reject reserved or malformed segments
    Given the "<schema>" schema
    When validated as JSON:
      """json
      {"oid": "<oid>", "param": {}}
      """
    Then validation is "<valid>"

    Examples:
      | schema          | oid                              | valid |
      | device_param    | stream                           | false |
      | device_param    |                                  | false |
      | device_param    | 1name                            | false |
      | device_param    | aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa | false |
      | device_param    | streaming                        | true  |
      | device_param    | Stream                           | true  |
      | device_param    | aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa  | true  |
      | component_param | stream                           | false |
      | component_param |                                  | false |
      | component_param | 1name                            | false |
      | component_param | aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa | false |
      | component_param | streaming                        | true  |
      | component_param | Stream                           | true  |
      | component_param | aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa  | true  |
      | component_param | stream/a                         | false |
      | component_param | a/stream                         | false |
      | component_param | a/stream/b                       | false |
      | component_param | a/streaming                      | true  |
      | component_param | a/Stream                         | true  |
      | component_param | a/0                              | true  |
      | component_param | a/-                              | true  |
