public with sharing class CaseOverdueService {
  public static final Integer OVERDUE_DAYS = 7;
  public static final String CLOSED_STATUS = 'Closed';

  public static void flagOverdue(List<Case> cases) {
    if (cases == null || cases.isEmpty()) {
      return;
    }
    Date overdueOnOrBefore = Date.today().addDays(-OVERDUE_DAYS);
    for (Case caseRecord : cases) {
      if (caseRecord == null) {
        continue;
      }
      caseRecord.Is_Overdue__c = isOverdue(caseRecord, overdueOnOrBefore);
    }
  }

  private static Boolean isOverdue(Case caseRecord, Date overdueOnOrBefore) {
    if (caseRecord.Status == CLOSED_STATUS || caseRecord.CreatedDate == null) {
      return false;
    }
    return caseRecord.CreatedDate.date() <= overdueOnOrBefore;
  }
}
