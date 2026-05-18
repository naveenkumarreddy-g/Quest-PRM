/*Created By: Ram.Induri
* Created Date: February.08.2021
* Description: Supporting SendRVMemberToNetExam for Lightning UI 
*/
public class SendRVMemberToNetExamController {
    public String Id{get;set;}
    public string callfunc{get;set;}
    public String result {get; set;} 
    private ApexPages.StandardController sctrl;
    
    public SendRVMemberToNetExamController(ApexPages.StandardController stdController) {
        this.sctrl = stdController;
        Id = ApexPages.currentPage().getParameters().get('id');
    }
    
    public void SendRVMemberToNetExam(){    
        result = NetExamWebServiceAPIHelper82.SendRVMemberToNetExam(Id);
        system.debug('result ***' + result);
        String uiTheme = UserInfo.getUIThemeDisplayed();
        if(uiTheme == 'Theme4u' || uiTheme == 'Theme4d'){
            callfunc='<script> showToast(); </script>';
        }
        else{
            callfunc='<script> alertResult(); </script>';
        }
    }
}