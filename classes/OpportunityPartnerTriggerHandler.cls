public class OpportunityPartnerTriggerHandler{
    
    public static void HistoryTrackingInsert(List<Opportunity_Partners__c > lOptyPartner){
        List<Opportunity_Partners_History__c> lOptyHistory = new List<Opportunity_Partners_History__c>();
        for(Opportunity_Partners__c o :lOptyPartner){
            Opportunity_Partners_History__c obj = new Opportunity_Partners_History__c();
            obj.Opportunity__c = o.Opportunity__c;
            obj.Partner__c = o.Partners__c;
            obj.Change__c='Created';
            obj.Partner_Role__c = o.Partner_Role__c;
            lOptyHistory.add(obj);
        }
        if(!lOptyHistory.isEmpty()) Insert lOptyHistory;
    }
    public static void HistoryTrackingdelete(List<Opportunity_Partners__c > lOptyPartner){
        List<Opportunity_Partners_History__c> lOptyHistory = new List<Opportunity_Partners_History__c>();
        for(Opportunity_Partners__c o :lOptyPartner){
            Opportunity_Partners_History__c obj = new Opportunity_Partners_History__c();
            obj.Opportunity__c = o.Opportunity__c;
            obj.Partner__c = o.Partners__c;
            obj.Change__c='Deleted';
            obj.Partner_Role__c = o.Partner_Role__c; 
            lOptyHistory.add(obj);
        }
        if(!lOptyHistory.isEmpty()) Insert lOptyHistory;
    }
}