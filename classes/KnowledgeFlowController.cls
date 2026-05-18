public class KnowledgeFlowController{
    public Flow.Interview.SCP_Knowledge_New_Record_Type_Override myflow {get; set;}
    public String getFinishLocation(){
        String finUrl;
        if(myflow != null) {
            finUrl = (String) myflow.getVariableValue('FinishLocation');
        }
        return finUrl;
    }
    public PageReference doRedirect(){
         return new PageReference('/lightning/o/Knowledge__kav/list?filterName=__Recent'); 
    }    
}