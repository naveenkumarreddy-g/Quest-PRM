public with sharing class DiscoverOrgInlineWrapperController {
    
    public boolean showLink { get; set; }
    private Id accountId;

    public DiscoverOrgInlineWrapperController(ApexPages.StandardController stdController) {
        accountId = stdController.getId();
    }
    
    public PageReference go() {
        showLink = false;
		PermissionSetAssignment p;
        
        try {
            p = [SELECT AssigneeId 
                 FROM PermissionSetAssignment 
                 WHERE PermissionSet.Name IN ('Access_to_DiscoverOrg_Administrator','Access_to_DiscoverOrg_Inline_Only', 'Access_to_DiscoverOrg')
                 and assigneeid = :UserInfo.getUserId() limit 1];
        }
             catch (Exception ex)
             {
                    return null;                  
             }
        
        if (p != null) showLink = true;
        return null;
    }
}