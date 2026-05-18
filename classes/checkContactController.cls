public class checkContactController {
    private string conId{get;set;}
    private string accId{get;set;}
    private string opp6{get;set;}
    private string opp3{get;set;}
    private string opp9{get;set;}
    private string taskId{get;set;}
    private string taskIdVal{get;set;}
    
    //for populating response lookup field
    private String respName;
    private String respId;
    
    public PageReference pageRef{get;set;}
    String url;
    
    public checkContactController(ApexPages.StandardController controller){
        try{
            taskIdVal = TaskId_Ref__c.getInstance('TaskId').Task_Id__c;
            conId = ApexPages.currentPage().getParameters().get('conid');
            accId = ApexPages.currentPage().getParameters().get('accId');
            opp6 = ApexPages.currentPage().getParameters().get('opp6');
            opp3 = ApexPages.currentPage().getParameters().get('opp3');
            opp9 = ApexPages.currentPage().getParameters().get('opp9');
            
            respName = ApexPages.currentPage().getParameters().get('respname');            
            if(String.isBlank(respName))
            	respName='';
            
            
            respId = ApexPages.currentPage().getParameters().get('respid');            
            if(String.isBlank(respId))
            	respId='';
            
            
            taskId = ApexPages.currentPage().getParameters().get(taskIdVal);
            
            //    Create OppName Defaults
            if(opp3 == null){
                String accName = '';
                Account acc = [Select Name from Account Where Id =: accId LIMIT 1];
                if(acc != null){
                    accName = acc.Name;
                }
                
                opp3 = UserInfo.getFirstName() + '+' + UserInfo.getLastName() + '+' + accName;
            }
            
            //    Set Default Opp Dates
            if(opp9 == null){
                opp9 = DATE.Today().addMonths(7).format();
            }
            
            
            System.debug('ApexPagess.currentPage().getUrl()::const:::'+ApexPages.currentPage().getUrl());
        }
        catch(Exception ex){
            ApexPages.addMessages(ex);
            
        }
    }
    public PageReference redirectToContactTab(){
        url = '/003/o';
        pageRef = new PageReference(url);
        pageRef.setRedirect(true);
        return pageRef;
    }
    
    public PageReference redirectToOpp(){
        
        system.debug('Contact idd: '  + conid);
        
        if(conId != null && String.valueOf(conId)!='' && String.valueOf(conId).StartsWith('003')){
            System.debug('ApexPages.currentPage().getUrl()::action:::'+ApexPages.currentPage().getUrl());
            //url = '/006/e?retURL=/'+EncodingUtil.urlEncode(conId,'UTF-8')+'&accid='+EncodingUtil.urlEncode(accId,'UTF-8')+'&conid='+EncodingUtil.urlEncode(conId,'UTF-8')+'&opp6='+EncodingUtil.urlEncode(opp6,'UTF-8')+'&lookupcmpgn=1&nooverride=1&opp3='+EncodingUtil.urlEncode(opp3,'UTF-8')+'&opp9='+EncodingUtil.urlEncode(opp9,'UTF-8')+'&opp11=01 - Prospecting&00NQ0000000fvZb='+((taskId == null)? '' : EncodingUtil.urlEncode(taskId,'UTF-8'));
            url = '/006/e?retURL=/'+((conId == null)? '' : EncodingUtil.urlEncode(conId,'UTF-8'))+'&accid='+((accId == null)? '' : EncodingUtil.urlEncode(accId,'UTF-8'))+'&conid='+((conId == null)? '' : EncodingUtil.urlEncode(conId,'UTF-8'))+'&opp6='+((opp6 == null)? '' : EncodingUtil.urlEncode(opp6,'UTF-8'))+'&lookupcmpgn=1&nooverride=1&opp3='+((opp3 == null)? '' : EncodingUtil.urlEncode(opp3,'UTF-8'))+'&opp9='+((opp9 == null)? '' : EncodingUtil.urlEncode(opp9,'UTF-8'))+'&opp11=01 - Prospecting&'+taskIdVal+'='+((taskId == null)? '' : EncodingUtil.urlEncode(taskId,'UTF-8')) + '&CF00Na0000009zOIH=' + respname + '&CF00Na0000009zOIH_lkid=' + respid;
            System.debug('url::action:::'+url);
            pageRef = new PageReference(url);
            pageRef.setRedirect(true);
            return pageRef;
        }
        else{
            ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.ERROR,'Contact could not be found during Opportunity creation.Please attach Contact with the record from where Opportunity is created.'));
        }
        return null;
    }

}