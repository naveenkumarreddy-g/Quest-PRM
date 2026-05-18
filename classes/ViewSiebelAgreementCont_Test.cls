@isTest(SEEALLDATA=TRUE)
public class ViewSiebelAgreementCont_Test {
	public string siebelUserName;
    public string qouteName;
    string AgreeId;
    static testMethod void TestViewSiebelAgreementCont1() {
    	User u = TestGenerateData.createUser('');
        system.runas(u){
        	Test.startTest();
            Account testAcc = createAccount();
            Contract Contr = CreateContract(testAcc);
            Test.setCurrentPageReference(new PageReference('ViewSiebelAgreement'));
            ApexPages.currentpage().getParameters().put('id', String.valueOf(Contr.id));
            ViewSiebelAgreementCont_Test Crtl= new ViewSiebelAgreementCont_Test();
            ApexPages.StandardController sc1 = new ApexPages.standardController(Contr);
            ViewSiebelAgreementCont controller = new ViewSiebelAgreementCont(sc1);
            controller.autoRun();
            Test.stopTest();
        }
    }
    static testMethod void TestViewSiebelAgreementCont_enu() {
        User u = TestGenerateData.createUser('ENU');
        system.runas(u){
        	Test.startTest();
            Account testAcc = createAccount();
            Contract Contr = CreateContract(testAcc);
            Test.setCurrentPageReference(new PageReference('ViewSiebelAgreement'));
            ApexPages.currentpage().getParameters().put('id', String.valueOf(Contr.id));
            ViewSiebelAgreementCont_Test Crtl= new ViewSiebelAgreementCont_Test();
            ApexPages.StandardController sc1 = new ApexPages.standardController(Contr);
            ViewSiebelAgreementCont controller = new ViewSiebelAgreementCont(sc1);
            controller.autoRun();
            Test.stopTest();
        }
    }
    static testMethod void TestViewSiebelAgreementCont_eng() {
        User u = TestGenerateData.createUser('ENG');
        system.runas(u){
        	Test.startTest();
            Account testAcc = createAccount();
            Contract Contr = CreateContract(testAcc);
            Test.setCurrentPageReference(new PageReference('ViewSiebelAgreement'));
            ApexPages.currentpage().getParameters().put('id', String.valueOf(Contr.id));
            ViewSiebelAgreementCont_Test Crtl= new ViewSiebelAgreementCont_Test();
            ApexPages.StandardController sc1 = new ApexPages.standardController(Contr);
            ViewSiebelAgreementCont controller = new ViewSiebelAgreementCont(sc1);
            controller.autoRun();
            Test.stopTest();
        }
    }
    static testMethod void TestViewSiebelAgreementCont_deu() {
        User u = TestGenerateData.createUser('DEU');
        system.runas(u){
        	Test.startTest();
            Account testAcc = createAccount();
            Contract Contr = CreateContract(testAcc);
            Test.setCurrentPageReference(new PageReference('ViewSiebelAgreement'));
            ApexPages.currentpage().getParameters().put('id', String.valueOf(Contr.id));
            ViewSiebelAgreementCont_Test Crtl= new ViewSiebelAgreementCont_Test();
            ApexPages.StandardController sc1 = new ApexPages.standardController(Contr);
            ViewSiebelAgreementCont controller = new ViewSiebelAgreementCont(sc1);
            controller.autoRun();
            Test.stopTest();
        }
    }
    public static Account CreateAccount(){
     Country__c c1 = new Country__c(Name = 'United States', Global_Geographic_Region__c = 'NAM', Active__c = true, Default_User_Organization__c = '84 - United States');
            insert c1;
        Account Acc = new Account(Name = 'TestAccount', Street__c = 'test street', City__c = 'Plano', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4', Country__c = c1.id, User_Organization__c='84 - United States', Status__c='Approved');
            insert Acc;
        return Acc;
    }
    public static Contract CreateContract(Account Accnt){
        Contract Contr1 = new Contract(AccountId=Accnt.id,
                                          StartDate= system.today(),
                                          ContractTerm= 12,
                                          Name= 'Test Contract',
                                          Siebel_Row_Id__c='testSiebelId'
            );
            insert Contr1;
        return Contr1;
    }
}