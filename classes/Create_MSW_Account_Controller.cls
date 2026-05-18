public with sharing class Create_MSW_Account_Controller {
public List<Contact> cont{get;set;}
public Account acc{get;set;}
 public String selectedValue { get; set; }
public List<thirdPartyAccountWrapper> accwrapper{get;set;}
public Third_Party_Account__c tpacc{get;set;}
public string primaryacc{get;set;}
public List<Third_Party_Account__c> selectedAccounts=new List<Third_Party_Account__c>();
public  string email{get;set;}
public PageReference resPage{get;set;}
public boolean nameflag{get;set;}
public Map<String,String> regs=new Map<String,String>();

    public Create_MSW_Account_Controller(ApexPages.StandardController controller) {
    cont=[select id,MSW_Username__c,Name,email,Create_MSW_Account_flag__c,Account_Postal__c,Account_Street__c,Account_City__c,account.Name,Street__c,title,city__c,Zip_Postal_Code__c,phone,fax,InvalidCharFlag__c,
    accountid,account.Siebel_Row_Id__c,Siebel_Row_Id__c from Contact where id=:ApexPages.currentPage().getParameters().get('id') limit 1];
    primaryacc=cont[0].account.Name;
    }
public List<thirdPartyAccountWrapper> getResults(){
  
        if(accwrapper==null){
         accwrapper=new List<thirdPartyAccountWrapper>();
             for(Third_Party_Account__c tpa:[select Id,Type__c,Name,Address__c,State__c,city__c,Partner_Type__c,Siebel_Row_ID__c,LatteOrgId__c,siebel_account_row_id__c from Third_Party_Account__c where siebel_account_row_id__c=:cont[0].account.Siebel_Row_Id__c limit 20]){
               accwrapper.add(new thirdPartyAccountWrapper(tpa));  
             }
        }
return accwrapper;
}

public boolean CheckRegs(){
boolean validchars;
boolean accnameflag=validateRegex(cont[0].account.Name,'^[-\\p{L}0-9&?#*+,._!@\\(\\)\" ]*$');
nameflag=validateRegex(cont[0].name,'^[-\\p{L}0-9&?#*+,._!@\\(\\)\" ]*$');
boolean titleflag=cont[0].title==null?true:validateRegex(cont[0].title,'^[-\\p{L}0-9&?#*+,._!@\\(\\)\" ]*$');//'[^\\p{L}0-9]'
boolean addressflag=cont[0].street__c==null?true:validateRegex(cont[0].street__c,'^[ \\p{L}0-9-&,._#*/]*$');
boolean accstreetflag=cont[0].Account_Street__c==null?true:validateRegex(cont[0].Account_Street__c,'^[ \\p{L}0-9-&,._#*/]*$');
boolean acccityflag=cont[0].Account_City__c==null?true:validateRegex(cont[0].Account_City__c,'^[ \\p{L}0-9-&,._#*/]*$');
boolean cityflag=cont[0].city__c==null?true:validateRegex(cont[0].city__c,'^[ \\p{L}0-9-&,._#*/]*$');
boolean zipcodeflag=cont[0].Zip_Postal_Code__c==null?true:validateRegex(cont[0].Zip_Postal_Code__c,'^[\\p{L}0-9- ]*$');
boolean acczipcodeflag=cont[0].Account_Postal__c==null?true:validateRegex(cont[0].Account_Postal__c,'^[\\p{L}0-9- ]*$');
boolean phoneflag=cont[0].phone==null?true:validateRegex(cont[0].phone,'^[0-9-.+)( ]*$');
boolean faxflag=cont[0].fax==null?true:validateRegex(cont[0].fax,'^[0-9-.+)( ]*$');

if(!nameflag || !titleflag || !addressflag || !cityflag || !zipcodeflag || !phoneflag || !faxflag ||!accnameflag ||!acczipcodeflag||!accstreetflag||!acccityflag){
validchars=false;
}else{
validchars=true;
}

return validchars;
}
/*public boolean RequiredFieldsFlag(){
    boolean reqcheck;
    boolean nameflag=cont[0].email==null?true:false;
    boolean zipflag=cont[0].Account_Postal__c==null?true:false;
    boolean accsiebelflag=cont[0].Account.siebel_Row_id__c==null?true:false;
    boolean ctsiebelflag=cont[0].siebel_Row_id__c==null?true:false;
    if(nameflag || zipflag|| accsiebelflag|| ctsiebelflag){
     reqcheck=true;
    }else{
    reqcheck=false;
    }
  return reqcheck;
}*/


 public PageReference cancel() {
        return new PageReference('/'+ApexPages.currentPage().getParameters().get('id'));
    } 
 
public void Submit(){
boolean validcharcheck;
Map<string,Id> conts=new Map<String,id>();
system.debug('selected value--'+selectedValue);
Boolean emailexists =[select id,email,LatteContactId__c from contact where LatteContactId__c!=null and email=:cont[0].email].size()>0 ? true : false;

                              /*  if(RequiredFieldsFlag()){
                                email='RequiredMissing';
                                  }*/
                                    if(emailexists){
                                         email='Enabled';
                                         }
                                     else if(!CheckRegs()&&email!='Enabled'&&!cont[0].InvalidCharFlag__c ){
                                           cont[0].InvalidCharFlag__c=true;
                                           update cont;
                                          email='Invalid';                              
                                          }else if(!cont[0].Create_MSW_Account_flag__c && email!='Invalid' && email!='Enabled'&&!cont[0].InvalidCharFlag__c ){     
                                                cont[0].Create_MSW_Account_flag__c=true;
                                                cont[0].LatteOrgId__c=selectedValue;
                                                update cont; 
                                                email='submitted';
                                            }   
                                         
} 
 
public boolean validateRegex(String field,String exp){
 Pattern MyPattern = Pattern.compile(exp);
 Matcher MyMatcher = MyPattern.matcher(field);
 Boolean result = MyMatcher.matches();
 return result;
 } 
 
 public class thirdPartyAccountWrapper {
        public Third_Party_Account__c acc{get; set;}
        public Boolean selected {get; set;}
        public thirdPartyAccountWrapper (Third_Party_Account__c a) {
            acc = a;
            selected = false;
        }
    }

}