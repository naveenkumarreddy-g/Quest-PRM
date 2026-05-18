public class POLineReviewController {
    public List <Purchase_Order_Line__c> POLines {get; set;}
    Purchase_Order__c POHead= new Purchase_Order__c();
    List<sObject> UpdList= new List<sObject>();
    public boolean POReject{get;set;}
    public boolean ParMtchDone{get;set;}
    public POLineReviewController (ApexPages.StandardController controller){
        
             POLines=[SELECT id, Line_Number__c, Line_Exceptions__c, Reject__c, Partner_Part_Number__c, Part_Number__c, Quantity__c, Unit_Price__c, List_Price__c, Delivery_Method__c, Authorized_Price__c, Line_Item_Type__c,
             PO_Product__c, Purchase_Order__c from Purchase_Order_Line__c where Purchase_Order__c =: ApexPages.currentpage().getParameters().get('id') order by Line_Number__c]; 
            System.debug('CSETHI: Inside Controller:POLInes ' +POLines + 'Party Match Done= ' + ParMtchDone); 
                
              
    }
    
        public PageReference saveAndReturn()
        {
            if(POLines.size()>0){
                for (Purchase_Order_Line__c PLines : POLines){
                    if(PLines.Reject__c)
                        POReject=true;
                }
            }
            POHead.Id= ApexPages.currentpage().getParameters().get('id');
            POHead.Line_Review_Done__c=true;
            if(POReject==true){
              POHead.Status__c='Rejected' ;
              POHead.Reject_Reason__c= 'Incorrect Part # Ordered';
            }
            UpdList.add(POHead);    
            UpdList.addAll(POLines);
            update UpdList;
            Map<string, id> POPartyMatch = new Map<string, id>();
            POPartyMatch.put('recordId', ApexPages.currentpage().getParameters().get('id'));
            Flow.Interview.EDI_Party_Match_Auto ParFlow = new Flow.Interview.EDI_Party_Match_Auto(POPartyMatch);
            ParFlow.start();
            if(POReject==true){
              PageReference page = new PageReference( '/lightning/r/Purchase_Order__c/'+ ApexPages.currentpage().getParameters().get('id')+ '/view');
              page.setRedirect(true);  
              return page;
            }else{
                 PageReference page = new PageReference( '/apex/POPartyReview?Id='+ ApexPages.currentpage().getParameters().get('id'));
             page.setRedirect(true);
             return page;
            }
//return null;
                     
        }
        public PageReference Cancel()
        {
            PageReference page = new PageReference( '/lightning/r/Purchase_Order__c/'+ ApexPages.currentpage().getParameters().get('id')+ '/view');
            page.setRedirect(true);
            return page;
                     
        }
    }