public with sharing class AccountTierService {
  public static final String TIER_STANDARD = 'Standard';
  public static final String TIER_GOLD = 'Gold';
  public static final String TIER_PLATINUM = 'Platinum';

  private static final Decimal GOLD_THRESHOLD = 100000;
  private static final Decimal PLATINUM_THRESHOLD = 1000000;

  public static void assignTiers(List<Account> accounts) {
    if (accounts == null || accounts.isEmpty()) {
      return;
    }
    for (Account accountRecord : accounts) {
      if (accountRecord == null) {
        continue;
      }
      accountRecord.Priority_Tier__c = tierFor(accountRecord.AnnualRevenue);
    }
  }

  private static String tierFor(Decimal annualRevenue) {
    if (annualRevenue == null || annualRevenue < GOLD_THRESHOLD) {
      return TIER_STANDARD;
    }
    if (annualRevenue >= PLATINUM_THRESHOLD) {
      return TIER_PLATINUM;
    }
    return TIER_GOLD;
  }
}
