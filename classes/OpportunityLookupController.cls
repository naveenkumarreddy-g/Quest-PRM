public class OpportunityLookupController {
    
    private ApexPages.StandardController stdController;
    public String redirectUrl {public get; private set;}
    public Boolean shouldRedirect {public get; private set;}
    public String opportunityId {get;set;}
    
    public OpportunityLookupController (ApexPages.StandardController cnt) {
        opportunityId = cnt.getId();
        stdController = cnt;
        redirectUrl = stdController.view().getUrl();
    }
    
    public PageReference realoadPage() {
        shouldRedirect = true;
        return null;
    }

}