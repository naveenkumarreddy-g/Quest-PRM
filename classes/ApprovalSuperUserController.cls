public without sharing class ApprovalSuperUserController {

    private Id approvalId;
    private ApexPages.StandardController sc;
    public string errorMsg = '';
    
    public ApprovalSuperUserController(ApexPages.StandardController stdController) {
        approvalId = stdController.getId();
        sc = stdController;
    }
    
	public PageReference onSubmit() {
        system.debug('*** ldw approval id ' + approvalId);
    
        errorMsg = '';
        
		if (approvalId != null) {
            Profile p = [Select Name from Profile where Id =: userinfo.getProfileid()];
            String pname = p.name;
            
            system.debug('*** ldw profile name ' + pname);
            
            if (FeatureManagement.checkPermission('Advanced_Approval_Super_User') || pname == 'System Admistrator')
            {
				sbaa__approval__c a = [select id, sbaa__assignedto__c, sbaa__assignedto__r.full_name__c
                                       from sbaa__approval__c where id = :approvalId limit 1];
                system.debug('*** ldw assigned to ' + a.sbaa__assignedto__r.full_name__c);
                
                a.sbaa__AssignedTo__c = UserInfo.getUserId();
                update a;
                
                system.debug('*** ldw set to ' + userinfo.getName());
                
                PageReference newPage = new PageReference('/apex/sbaa__Approve');     
                newPage.getParameters().put('id', approvalId); 
                newPage.setRedirect(true); 
                return newPage;
                                
            }
        }
        
        errorMsg = 'Only Approval Super Users can take ownership of an approval request.';
        ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error, errorMsg));
        return null;
    }
}