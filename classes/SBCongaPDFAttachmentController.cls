public without sharing class SBCongaPDFAttachmentController {
    
    public Id invoiceid{get;set;}
    public String redirectUrl {get; set;}
     public SBCongaPDFAttachmentController(ApexPages.StandardController sc) {
        invoiceid = ApexPages.currentPage().getParameters().get('id');
         system.debug('id'+invoiceid);
    }

    public  void callingCongaComposer()
    {
        system.debug('work'+invoiceid);
        Map<String, String> resp = SBCongaPDFAttachment.callingCongaMethod(invoiceid);
        if(resp.containsKey('invoiceAttachmentId')){
            redirectUrl = URL.getSalesforceBaseUrl().toExternalForm()+'/servlet/servlet.FileDownload?file='+resp.get('invoiceAttachmentId');
        }else{
            redirectUrl = '';
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR, resp.get('error')));
        }
        
        System.debug('redirectUrl: '+redirectUrl);
    }
}