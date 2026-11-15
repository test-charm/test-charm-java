Feature: Prepare and verify data through JPA

  Scenario: Prepare and verify entity data
    Given exists data:
      """
      CUSTOMER: {...}
      """
    Then all data should be:
    """
      CUSTOMER: {...}
    """
