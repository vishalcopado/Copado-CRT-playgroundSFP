@IsTest
private class CaseOverdueServiceTest {
  @IsTest
  static void flagOverdue_sixDaysOld_setsFalse() {
    Case caseRecord = caseCreatedDaysAgo(6, 'New');
    caseRecord.Is_Overdue__c = true;

    CaseOverdueService.flagOverdue(new List<Case>{ caseRecord });

    Assert.areEqual(false, caseRecord.Is_Overdue__c);
  }

  @IsTest
  static void flagOverdue_exactlySevenDaysOld_setsTrue() {
    Case caseRecord = caseCreatedDaysAgo(7, 'New');

    CaseOverdueService.flagOverdue(new List<Case>{ caseRecord });

    Assert.areEqual(true, caseRecord.Is_Overdue__c);
  }

  @IsTest
  static void flagOverdue_closedOldCase_setsFalse() {
    Case caseRecord = caseCreatedDaysAgo(8, CaseOverdueService.CLOSED_STATUS);
    caseRecord.Is_Overdue__c = true;

    CaseOverdueService.flagOverdue(new List<Case>{ caseRecord });

    Assert.areEqual(false, caseRecord.Is_Overdue__c);
  }

  @IsTest
  static void flagOverdue_nullCreatedDate_setsFalse() {
    Case caseRecord = new Case(
      Status = 'New',
      Subject = 'No created date',
      Is_Overdue__c = true
    );

    CaseOverdueService.flagOverdue(new List<Case>{ caseRecord });

    Assert.isNull(caseRecord.CreatedDate);
    Assert.areEqual(false, caseRecord.Is_Overdue__c);
  }

  @IsTest
  static void flagOverdue_nullOrEmptyList_doesNothing() {
    Test.startTest();
    CaseOverdueService.flagOverdue(null);
    CaseOverdueService.flagOverdue(new List<Case>());
    Integer queries = Limits.getQueries();
    Integer dmlStatements = Limits.getDmlStatements();
    Test.stopTest();

    Assert.areEqual(0, queries);
    Assert.areEqual(0, dmlStatements);
  }

  @IsTest
  static void flagOverdue_bulk200_setsEveryRecordWithoutSoqlOrDml() {
    List<Case> persisted = new List<Case>();
    List<Integer> persistedDays = new List<Integer>();
    List<Integer> slotKinds = new List<Integer>();

    for (Integer index = 0; index < 200; index++) {
      Integer kind = Math.mod(index, 5);
      slotKinds.add(kind);
      if (kind == 4) {
        continue;
      }
      persisted.add(
        new Case(
          Status = kind == 3 ? CaseOverdueService.CLOSED_STATUS : 'New',
          Subject = 'Bulk ' + index
        )
      );
      persistedDays.add(daysBeforeToday(kind));
    }

    insert persisted;
    for (Integer index = 0; index < persisted.size(); index++) {
      Test.setCreatedDate(
        persisted[index].Id,
        createdDateTime(persistedDays[index])
      );
    }

    Map<Id, Case> reloaded = new Map<Id, Case>(
      [
        SELECT Id, Status, CreatedDate, Is_Overdue__c
        FROM Case
        WHERE Id IN :persisted
      ]
    );

    List<Case> cases = new List<Case>();
    List<Boolean> expected = new List<Boolean>();
    Integer persistedIndex = 0;
    for (Integer kind : slotKinds) {
      if (kind == 4) {
        cases.add(
          new Case(
            Status = 'New',
            Subject = 'Null created date',
            Is_Overdue__c = true
          )
        );
        expected.add(false);
      } else {
        cases.add(reloaded.get(persisted[persistedIndex].Id));
        expected.add(kind == 0 || kind == 2);
        persistedIndex++;
      }
    }

    Test.startTest();
    CaseOverdueService.flagOverdue(cases);
    Integer queries = Limits.getQueries();
    Integer dmlStatements = Limits.getDmlStatements();
    Test.stopTest();

    Assert.areEqual(0, queries);
    Assert.areEqual(0, dmlStatements);
    Assert.areEqual(200, cases.size());
    for (Integer index = 0; index < cases.size(); index++) {
      Assert.areEqual(
        expected[index],
        cases[index].Is_Overdue__c,
        'Unexpected Is_Overdue__c at index ' + index
      );
    }
  }

  private static Case caseCreatedDaysAgo(
    Integer daysBeforeToday,
    String status
  ) {
    Case caseRecord = new Case(
      Status = status,
      Subject = 'Created ' + daysBeforeToday + ' days ago'
    );
    insert caseRecord;
    Test.setCreatedDate(caseRecord.Id, createdDateTime(daysBeforeToday));
    return [
      SELECT Id, Status, CreatedDate, Is_Overdue__c
      FROM Case
      WHERE Id = :caseRecord.Id
    ];
  }

  private static DateTime createdDateTime(Integer daysBeforeToday) {
    return DateTime.newInstance(
      Date.today().addDays(-daysBeforeToday),
      Time.newInstance(12, 0, 0, 0)
    );
  }

  private static Integer daysBeforeToday(Integer kind) {
    if (kind == 0) {
      return 7;
    }
    if (kind == 1) {
      return 6;
    }
    if (kind == 2) {
      return 8;
    }
    return 10;
  }
}
