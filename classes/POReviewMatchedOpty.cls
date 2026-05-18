public class POReviewMatchedOpty {
    public List <PO_Matched_Oppotunities__c> OptyList {get; set;}
    public string OptyId {get; set;}
    public string MatchId {get; set;}
    list<sObject> UpdateList= new list<sObject>();
    set<PO_Matched_Oppotunities__c> optyValues;
    PO_Matched_Oppotunities__c mtchOpty =new PO_Matched_Oppotunities__c();
    public POReviewMatchedOpty(ApexPages.StandardController controller) {
                OptyList=[SELECT id, Matched_Opportunity__c, Purchase_Order__c, Select__c, Stage__c, Matched_Opportunity__r.id, Account__c,


                Account_Country__c, Account_Site__c, Opportunity_Type__c,Partner_Name__c, Primary_Partner__c, Deal_Reg_Id__c, Oppty_Amount__c from PO_Matched_Oppotunities__c


                 where Purchase_Order__c=:ApexPages.currentpage().getParameters().get('id') LIMIT 10];
        System.debug('CSETHI: MatchedOptyList:ListSize ' +OptyList.size()+ ' MatchedRec: ' +MatchId + '  Values:: ' +OptyList );
    }
    
    public Pagereference SelectOpty(){
        
        return null;    
    }
    public Pagereference saveAndContinueOpty(){
        if(OptyList.size()>0)
        {
           if(MatchId!=null){
               if(UpdateList.size()>0)
                        UpdateList.clear();
                mtchOpty.Select__c=true;
                mtchOpty.Id = MatchId;
                UpdateList.add(mtchOpty);
            }
            System.debug('CSETHI: SaveInitialList:ListSize ' +UpdateList.size()+ ' MatchedRec: ' +MatchId + '  Values:: ' +UpdateList );
        }
        //if(OptyId!=null)
        {
            Purchase_Order__c POHead= new Purchase_Order__c();
            POHead.Id= ApexPages.currentpage().getParameters().get('id');
            POHead.Opportunity__c =OptyId;
            POHead.Opty_Review_Done__c=true;
            UpdateList.add(POHead);
        }
        if(UpdateList.size()>0)
                Update UpdateList;
        PageReference page = new PageReference( '/lightning/r/Purchase_Order__c/'+ ApexPages.currentpage().getParameters().get('id')+ '/view');
        page.setRedirect(true);
        return page;
  }
        public PageReference Cancel()
    {
        PageReference page = new PageReference( '/lightning/r/Purchase_Order__c/'+ ApexPages.currentpage().getParameters().get('id')+ '/view');
        page.setRedirect(true);
        return page;
        
    }
    public PageReference Previous()
    {
        PageReference page = new PageReference( '/apex/POPartyReview?Id='+ ApexPages.currentpage().getParameters().get('id'));
        page.setRedirect(true);
        return page;
        
    }
}