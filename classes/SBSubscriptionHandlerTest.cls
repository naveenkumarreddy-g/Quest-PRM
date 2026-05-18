@IsTest
private class SBSubscriptionHandlerTest {

    @TestSetup
    static void setupData() {
        SBQQ.TriggerControl.disable();
        List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{
            new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = false),
            new Trigger_Switch__c(Name='Subscription', Trigger_Function__c=false)
        };
        insert triggerSwitch;
        Account a = new Account(Name = 'Test Acct');
        insert a;

        Contract ct = new Contract(
            AccountId = a.Id,
            StartDate = Date.today(),
            Status    = 'Draft'
        );
        ct.SBQQ__RenewalUpliftRate__c = 5;
        insert ct;

        Product2 p = new Product2(Name = 'Test Product', IsActive = true);
        insert p;

        SBQQ__Subscription__c sub = new SBQQ__Subscription__c();
        sub.SBQQ__Contract__c = ct.Id;
        sub.SBQQ__RenewalUpliftRate__c = 1;

        sub.SBQQ__Product__c = p.Id;
        sub.SBQQ__Quantity__c = 1;
        insert sub;
        SBQQ.TriggerControl.enable();
    }

    @IsTest
    static void updateRenewalUpliftRateFromContractTest() {
        Contract ct = [
            SELECT Id, SBQQ__RenewalUpliftRate__c
            FROM Contract LIMIT 1
        ];

        Contract oldCt = new Contract(Id = ct.Id);
        oldCt.SBQQ__RenewalUpliftRate__c = ct.SBQQ__RenewalUpliftRate__c;

        ct.SBQQ__RenewalUpliftRate__c = 9;
        update ct;

        Map<Id, Contract> oldMap = new Map<Id, Contract>{ ct.Id => oldCt };

        Test.startTest();
        SBSubscriptionHandler.updateRenewalUpliftRateFromContract(new List<Contract>{ ct }, oldMap);
        Test.stopTest();

        System.assertEquals(
            9,
            ct.SBQQ__RenewalUpliftRate__c,
            'Subscription uplift rate should be updated to match the Contract uplift rate'
        );
    }

    @IsTest
    static void updateRenewalUpliftRateFromContractTest2() {
        Contract ct = [
            SELECT Id, SBQQ__RenewalUpliftRate__c
            FROM Contract LIMIT 1
        ];

        SBQQ__Subscription__c s1 = new SBQQ__Subscription__c();
        s1.SBQQ__Contract__c = ct.Id;
        s1.SBQQ__RenewalUpliftRate__c = null;

        SBQQ__Subscription__c s2 = new SBQQ__Subscription__c();
        s2.SBQQ__Contract__c = ct.Id;
        s2.SBQQ__RenewalUpliftRate__c = 3;

        Test.startTest();
        SBSubscriptionHandler.updateRenewalUpliftRateFromContract(new List<SBQQ__Subscription__c>{ s1, s2 });
        Test.stopTest();

        System.assertEquals(ct.SBQQ__RenewalUpliftRate__c, s1.SBQQ__RenewalUpliftRate__c);
    }
}