global class SSEvalRequestModel {
    global String evalRequestId {set; get;}
    global String name {set; get;}
    global String evalRequestUrl {set; get;}
    global String account {set; get;}
    global String evalTerm {set; get;}
    global DateTime startDate {set; get;}
    global String shipToContact {set; get;}
    global String shipToEmail {set; get;}
    global String shipToPhone {set; get;}
    global String lead {set; get;}
    global String streetAddress {set; get;}
    global String city {set; get;}
    global String stateProvince {set; get;}
    global String zipCode {set; get;}
    global String status {set; get;}
    
    global SSEvalRequestModel(){}
    
    global SSEvalRequestModel(Eval_Request__c evalReq){
        this.name = evalReq.name;
        this.evalRequestId = evalReq.Id;
        this.account = evalReq.Account__c;
        this.evalTerm = evalReq.Eval_Term__c;
        this.startDate = evalReq.Start_Date__c;
        this.shipTocontact = evalReq.Ship_To_Contact__c;
        this.shipToPhone = evalReq.Ship_To_Phone__c;
        this.shipToEmail = evalReq.Ship_To_Email__c;
        this.lead = evalReq.Lead__c;
        this.streetAddress = evalReq.Address__c;
        this.city = evalReq.City__c;
        this.zipCode = evalReq.Zip_Code__c;
        this.stateProvince = evalReq.State__c;
        this.evalRequestUrl = SSUtil.getSObjectUrl(evalReq.Id);
        this.status = evalReq.Eval_Status__c;
    }
}