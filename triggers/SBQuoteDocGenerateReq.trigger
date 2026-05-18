trigger SBQuoteDocGenerateReq on SB_Quote_Doc_Generate_Req__c (before insert) {
    if(Trigger.isBefore && Trigger.isInsert){
        SBQuoteDocumentGeneratorHelper.updateSBQuoteDocGenReqWithData(Trigger.New);
    }
}