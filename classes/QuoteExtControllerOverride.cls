public with sharing class QuoteExtControllerOverride {
    private Id quoteId;
    public QuoteExtControllerOverride(ApexPages.StandardController stdController) {
        quoteId = stdController.getId();
    }
    public PageReference onSubmit() {
        if (quoteId != null) {
            
            try 
            {
                SBAA.ApprovalAPI.submit(quoteId, SBAA__Approval__c.CPQ_Quote__c);
                
            } catch (DMLException de) {
                
                String message = de.getDmlMessage(0);
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, message));
                return null;
                
            }            
            catch (Exception e)
            {
                string message = e.getMessage() + '<br /><br />' + 
                    'Type: ' + e.getTypeName() + '<br />' + 
                    'Cause: ' + e.getCause() + '<br />' + 
                    'Stack Trace String: ' + e.getStackTraceString();
                if (message.containsIgnoreCase('Class.sbaa.ApprovalTreeProcessor.resolveApprovers')) message += '<br /><br />Possible Cause:  Dynamic Approver field on the quote is null or points to a user who does not have an Approver reocrd.';
                if (message.containsIgnoreCase('Class.sbaa.ApprovalTreeProcessor.generateApprovals')) message += '<br /><br />Possible Cause:  Syntax error with Approval Rule, verify that Advanced Condition does not reference a non-existant number.';
                
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, message));
                return null;
            }
        }
        
        return new PageReference('/' + quoteId);
    }
    public PageReference onRecall() {
        if (quoteId != null) {
            SBAA.ApprovalAPI.recall(quoteId, SBAA__Approval__c.CPQ_Quote__c);
        }
        return new PageReference('/' + quoteId);
    }


    public pagereference goBack() {
        String qId = ApexPages.currentPage().getParameters().get('id');
        Pagereference pg =  new Pagereference('/'+qId);
        pg.setRedirect(true);
        return pg;
    }

}