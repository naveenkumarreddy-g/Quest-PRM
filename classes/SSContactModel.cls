global class SSContactModel {
    global String contactId {set; get;}
    global String contactUrl {set; get;}
    global String email {set; get;}
    global String firstName {set; get;}
    global String lastName {set; get;}
    global String jobTitle {set; get;}
    global String companyName {set; get;}
    global String phone {set; get;}
    global Boolean optIn {set; get;}
    global String contactRole {set; get;}
    global String culture {set; get;}
    global String contactType {set; get;}
    global String contactSiebelRowId {set; get;}

    global SSContactModel() {}

    global SSContactModel(Contact contact){
        this.contactId = contact.Id;
        this.email = contact.Email;
        this.firstName = contact.FirstName;
        this.lastName = contact.LastName;
        this.jobTitle = contact.Job_Title__c;
        this.phone = contact.Phone;
        this.optIn = contact.Email_Opt_in__c;
        this.contactUrl = SSUtil.getSObjectUrl(contact.Id);
        this.contactRole = contact.Role__c;
        this.culture = contact.Culture__c;
        this.contactSiebelRowId = contact.Siebel_Row_Id__c;
        //this.companyName = contact.ccrz__CompanyName__c;
    }
}