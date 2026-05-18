public class LookupParentController {
    
    private ApexPages.StandardController stdController;
    public String redirectUrl {public get; private set;}
    public Boolean shouldRedirect {public get; private set;}
    public String quoteId {get;set;}
    
    public LookupParentController(ApexPages.StandardController cnt) {
        quoteId = cnt.getId();
        stdController = cnt;
        redirectUrl = stdController.view().getUrl();
    }
    
    public PageReference realoadPage() {
        shouldRedirect = true;
        return null;
    }

}