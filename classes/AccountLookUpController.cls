/*******************************************************************************
Name : AccountLookUpController 
Created By : Link (hisoft Offshore)
Creted Date : 19th Dec 2011 
Description : controller for AccountLookUp page.
*******************************************************************************/
public with sharing class AccountLookUpController {
	
	public List<Account> accList{get;set;}
	
	public AccountLookUpController(){
		accList = new List<Account>();
		
		String roleType = System.currentPageReference().getParameters().get('roleType');
		
		accList = [Select a.Street__c, a.Site, a.Sales_Channel__c, a.Partner__c, a.Competitor__c, a.Name, a.Id, a.CountryState__c, a.Country__c, a.City__c From Account a where a.Sales_Channel__c = :roleType and  a.Partner__c = true];
	}
	
	 public PageReference chooseAccount(){
	 	String accountName = System.currentPageReference().getParameters().get('accountName');
	 	return new PageReference('javascript:document.getElementById("{!$Component.thePage.theForm.theBlock.theHiddenInput}").value ='+accountName+';window.close();');
	 }	 
}