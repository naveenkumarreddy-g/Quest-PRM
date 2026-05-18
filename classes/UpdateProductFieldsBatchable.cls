global class UpdateProductFieldsBatchable implements Database.Batchable<sObject>,Database.AllowsCallouts, Database.RaisesPlatformEvents, Database.Stateful{
//Test class name: Test_UpdateProductFieldsBatchable
    global final String Query;
    global final String pBU,pSA,pFam,pInt;
    global final String pBUValue, pSAValue, pFamValue, pIntValue;
    Set<Id> phId;
    global UpdateProductFieldsBatchable(String q, String BU, String SA, String Fam,  String Interest, Set<Id> phIds) {
        //(String q, String BU, String BUValue, String SA, String SAValue, String Fam, String FamValue, String Interest, String InterestValue,Set<Id> phIds) {
		Query=q;
        pBu = BU;// pBUValue = BUValue;
        pSA = SA;// pSAValue = SAValue;
        pFam = Fam;// pFamValue = FamValue;
        pInt = Interest; //pIntValue = InterestValue;
        phId = phIds;
 	}
	global Database.QueryLocator start(Database.BatchableContext BC){
      return Database.getQueryLocator(Query);
   }
    
    global void execute(Database.BatchableContext BC, List<sObject> scope){
        system.debug('Total number of Products to be updated: '+ scope.size());
     for(sobject s : scope){
         Product2 prd = (Product2)s;		
         s.put(pBU,prd.Product_Hierarchy__r.Business_Unit__c);
         s.put(pSA,prd.Product_Hierarchy__r.Solution_Area__c);    
         s.put(pFam,prd.Product_Hierarchy__r.Level2__c);             
         s.put(pInt,prd.Product_Hierarchy__r.Level3__c);
     }
     update scope;
    }
 
    global void finish(Database.BatchableContext BC){
        system.debug('Product Hierarchy field updates in Product is completed');
    }

}