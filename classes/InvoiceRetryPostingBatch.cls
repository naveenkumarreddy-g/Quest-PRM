global with sharing class InvoiceRetryPostingBatch implements Database.Batchable<sObject>,Database.AllowsCallouts {
	
	public Database.QueryLocator start(Database.BatchableContext BC){
		String invoiceStatus = GlobalConstant.ORDER_STATUS_DRAFT;
		String batch = 'Batch 1';

		String query ='SELECT ID,blng__InvoiceStatus__c,blng__Notes__c FROM blng__Invoice__c WHERE blng__InvoiceStatus__c =: invoiceStatus AND CreatedDate <= TODAY AND CreatedDate >= LAST_N_MONTHS:3 AND SB_Order__r.blng__InvoiceBatch__c =: batch ORDER BY CreatedDate ASC';
		System.debug('InvoiceRetryPostingBatch:start:query: '+ query);
		return Database.getQueryLocator(query);
	}
	
	global void execute(Database.BatchableContext BC, List<blng__Invoice__c> invoiceToPost) {
		List<String> invoiceIds = new List<String>();
		
		try{
			for(blng__Invoice__c invoices: invoiceToPost){
				invoiceIds.add(invoices.Id);
			}
			
			InvoiceTaxHelper.calculateTax(invoiceIds);
			
			//Update Invoices to Posted
			for(blng__Invoice__c inv: invoiceToPost){
				inv.blng__InvoiceStatus__c = 'Posted';
			}
			update invoiceToPost; 
			
		}catch(Exception ex){
			System.debug('InvoiceRetryPostingBatch:execute' + ex.getMessage());
			for(blng__Invoice__c inv: invoiceToPost){
				inv.blng__Notes__c = ex.getMessage();
			}
			update invoiceToPost;
		}
	}
	
	global void finish(Database.BatchableContext BC) {
	}
}