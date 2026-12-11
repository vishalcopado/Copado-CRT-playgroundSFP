@IsTest
private class AccountTierServiceTest {
    @IsTest
  static void assignTiers_exactPlatinumThreshold_setsPlatinum() {
    Account accountRecord = new Account(AnnualRevenue = 1000000);

    AccountTierService.assignTiers(new List<Account>{ accountRecord });

    Assert.areEqual(
      AccountTierService.TIER_PLATINUM,
      accountRecord.Priority_Tier__c
    );
  }

  @IsTest
  static void assignTiers_justBelowPlatinum_setsGold() {
    Account accountRecord = new Account(AnnualRevenue = 999999);

    AccountTierService.assignTiers(new List<Account>{ accountRecord });

    Assert.areEqual(
      AccountTierService.TIER_GOLD,
      accountRecord.Priority_Tier__c
    );
  }

  @IsTest
  static void assignTiers_exactGoldThreshold_setsGold() {
    Account accountRecord = new Account(AnnualRevenue = 100000);

    AccountTierService.assignTiers(new List<Account>{ accountRecord });

    Assert.areEqual(
      AccountTierService.TIER_GOLD,
      accountRecord.Priority_Tier__c
    );
  }

  @IsTest
  static void assignTiers_justBelowGold_setsStandard() {
    Account accountRecord = new Account(AnnualRevenue = 99999);

    AccountTierService.assignTiers(new List<Account>{ accountRecord });

    Assert.areEqual(
      AccountTierService.TIER_STANDARD,
      accountRecord.Priority_Tier__c
    );
  }

  @IsTest
  static void assignTiers_nullRevenue_setsStandard() {
    Account accountRecord = new Account();

    AccountTierService.assignTiers(new List<Account>{ accountRecord });

    Assert.areEqual(
      AccountTierService.TIER_STANDARD,
      accountRecord.Priority_Tier__c
    );
  }

  @IsTest
  static void assignTiers_nullOrEmptyList_doesNothing() {
    AccountTierService.assignTiers(null);
    AccountTierService.assignTiers(new List<Account>());

    Assert.areEqual(0, Limits.getQueries());
    Assert.areEqual(0, Limits.getDmlStatements());
  }

  @IsTest
  static void assignTiers_bulk200_setsEveryTierWithoutSoqlOrDml() {
    List<Account> accounts = new List<Account>();
    List<String> expectedTiers = new List<String>();
    for (Integer index = 0; index < 200; index++) {
      Integer bucket = Math.mod(index, 4);
      if (bucket == 0) {
        accounts.add(new Account(AnnualRevenue = 1000000));
        expectedTiers.add(AccountTierService.TIER_PLATINUM);
      } else if (bucket == 1) {
        accounts.add(new Account(AnnualRevenue = 100000));
        expectedTiers.add(AccountTierService.TIER_GOLD);
      } else if (bucket == 2) {
        accounts.add(new Account(AnnualRevenue = 99999));
        expectedTiers.add(AccountTierService.TIER_STANDARD);
      } else {
        accounts.add(new Account());
        expectedTiers.add(AccountTierService.TIER_STANDARD);
      }
    }

    Integer queriesBefore = Limits.getQueries();
    Integer dmlBefore = Limits.getDmlStatements();

    AccountTierService.assignTiers(accounts);

    Assert.areEqual(queriesBefore, Limits.getQueries());
    Assert.areEqual(dmlBefore, Limits.getDmlStatements());
    Assert.areEqual(200, accounts.size());
    for (Integer index = 0; index < accounts.size(); index++) {
      Assert.areEqual(
        expectedTiers[index],
        accounts[index].Priority_Tier__c,
        'Unexpected tier at index ' + index
      );
    }
    }
}
