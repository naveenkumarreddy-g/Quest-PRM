/*******************************************************************************
Name : OpportunityPartnerController 
Created By : Link (hisoft Offshore)
Creted Date : 18th Dec 2011 
Description : controller for OpportunityPartner page.
*******************************************************************************/
public with sharing class OpportunityPartnerController {
	public Opportunity_Partners__c op{get;set;}
	
	public OpportunityPartnerController (ApexPages.StandardController controller){
		this.op = (Opportunity_Partners__c)controller.getRecord();
    }
    
     public PageReference save(){
     	if(op.Partners__c != null){
     		List<Opportunity_Partners__c> opList = [select id from Opportunity_Partners__c where Opportunity__c = :op.Opportunity__c and Partners__c = :op.Partners__c];
     		if(opList != null && opList.size() != 0){
				ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.WARNING, 'The same partner account cannot exist more than once on the same opportunity');
				ApexPages.addmessage(myMsg); 
				return null;
     		}
		}else{
			ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.WARNING, 'Please choose a partner.');
			ApexPages.addmessage(myMsg); 
			return null;
		}
		
		if(op.Partner_Role__c == null){
			ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.WARNING, 'Please choose a partner role.');
			ApexPages.addmessage(myMsg); 
			return null;
		}
		
		Opportunity opp = [Select o.Id, o.AccountId From Opportunity o where id = :op.Opportunity__c];
		Account acc = [Select a.RecordTypeId, a.Id From Account a where id = :opp.AccountId];
		RecordType rt = [Select r.Name, r.Id From RecordType r where id = :acc.RecordTypeId];
		
		if(rt.Name != null && (rt.Name).equals('Partner Account Record Type')){
			ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.WARNING, 'Cannot create or update opportunity if account is a partner account.');
			ApexPages.addmessage(myMsg); 
			return null;
		}
		
     	insert op;
     	return new PageReference('/' + op.Opportunity__c);
     } 
     
     public PageReference cancel(){
     	return new PageReference('/' + op.Opportunity__c);
     } 
    
    public static boolean partnerCanBePrimary(string partnerRole)
    {
		if (partnerRole == 'Distributor' || partnerRole == 'Referral' || partnerRole == 'Influencer' || partnerRole == 'Managed Service Provider')         
            return false;
        else
            return true;
    }
    public static List<string> nonPrimaryNonDistiRoles()
    {
        return new list<string>{'Referral', 'Influencer', 'Managed Service Provider'};
    }
}