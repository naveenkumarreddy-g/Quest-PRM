public class RenewalOrderLinesController {
	//list <OrderItem> OLine {get; set;}
	public Id InputOrderID {get; set;}
    public  list<OrderItem> GetRenewalOrderLines(){
     Order ordDetail = [select id, Consolidate_Order_Confirmation_Email__c from order where id =: InputOrderID limit 1];
      if(ordDetail.Consolidate_Order_Confirmation_Email__c){
        Map<Id, OrderItem> fwdMaintId = new Map<Id, OrderItem>();
        list <OrderItem>   NewOLine= new List <OrderItem>();
     list <OrderItem>   OLineAll= [SELECT id, Quantity,OrderId,SBQQ__QuotedQuantity__c,SBQQ__OrderedQuantity__c,Extended_Quantity__c,EndDate,ServiceDate,Product2Id,Product_code__c, Product_Description__c, SB_SegmentKey__c, SBQQ__SegmentKey__c,
                                     ProductFamily__c,InterfaceToORacle__c,Oracle_Inventory_Number__c,OracleLineType__c,QSFT_Oracle_Line_Type__c,Quote_Line_Type__c,SBQQ__QuoteLine__r.Renewed_Asset__c,SBQQ__QuoteLine__r.SBQQ__RequiredBy__c,SBQQ__QuoteLine__r.SBQQ__RequiredBy__r.SBQQ__RequiredBy__c,SBQQ__QuoteLine__r.SBQQ__OptionType__c
                                   FROM OrderItem where OrderId =: InputOrderID AND InterfaceToORacle__c=true and ((Quote_Line_Type__c <> 'Back Maintenance') OR (Quote_Line_Type__c = 'Back Maintenance' and Product_code__c = 'REINSTATE-IM')) order by EndDate DESC];
     List<OrderItem> OLine = getUpdatedOIs(OLineAll);
     for(OrderItem oi : OLine)
         if(oi.Quote_Line_Type__c == 'Forward Maintenance')
     		fwdMaintId.put(oi.SBQQ__QuoteLine__r.SBQQ__RequiredBy__c, oi);
     for(OrderItem oi : OLine)   
        if((oi.Quote_Line_Type__c == 'Renewal Maintenance' && fwdMaintId.containsKey(oi.SBQQ__QuoteLine__r.Id)) || (oi.Quote_Line_Type__c == 'Renewal Maintenance' && oi.SBQQ__QuoteLine__r.SBQQ__OptionType__c == 'Component' && fwdMaintId.containsKey(oi.SBQQ__QuoteLine__r.SBQQ__RequiredBy__c) ))	{}
        else
           NewOLine.add(oi); 
      system.debug('CSETHI'+'Consolidated Line Details -'+OLine );
      system.debug('GK-RenewalOrderLinesController: '+' Line items - '+ NewOLine); 
       return NewOLine;
      }
        else
        {
            list <OrderItem>   OLineAll= [SELECT id, Quantity,OrderId,SBQQ__QuotedQuantity__c,SBQQ__OrderedQuantity__c,Extended_Quantity__c,EndDate,ServiceDate,Product2Id,Product_code__c, Product_Description__c,
                                     ProductFamily__c,InterfaceToORacle__c,Oracle_Inventory_Number__c,OracleLineType__c,QSFT_Oracle_Line_Type__c, SB_SegmentKey__c, SBQQ__SegmentKey__c 
                                   FROM OrderItem where OrderId =: InputOrderID AND InterfaceToORacle__c=true order by EndDate DESC];
            List<OrderItem> OLine = getUpdatedOIs(OLineAll);
          system.debug('CSETHI'+'All Line Details -'+OLine );
           return OLine;
        }
    }

    public static List<OrderItem> getUpdatedOIs(List<OrderItem> ois){
      List<OrderItem> toReturn = new List<OrderItem>();
      Map<String, Date> oiKeyToMaxDate = new Map<String, Date>();
      for(OrderItem oi: ois){
        String segKey = String.isNotBlank(oi.SB_SegmentKey__c) ? oi.SB_SegmentKey__c : (String.isNotBlank(oi.SBQQ__SegmentKey__c) ? oi.SBQQ__SegmentKey__c : '');
        String mainKey = oi.OrderId+segKey;
        if(String.isNotBlank(segKey) && oi.EndDate != null && (!oiKeyToMaxDate.containsKey(mainKey) || oiKeyToMaxDate.get(mainKey) < oi.EndDate)){
            oiKeyToMaxDate.put(mainKey, oi.EndDate);
        }
      }
      Set<String> oiFromSegmentInThisEmail = new Set<String>();
      for(OrderItem oi: ois){
        String segKey = (String.isNotBlank(oi.SB_SegmentKey__c) ? oi.SB_SegmentKey__c : (String.isNotBlank(oi.SBQQ__SegmentKey__c) ? oi.SBQQ__SegmentKey__c : ''));
        String fullKeyForDate = oi.OrderId+segKey;
        if(String.isBlank(segKey) || !oiFromSegmentInThisEmail.contains(fullKeyForDate)){
          if(String.isNotBlank(segKey)){
            oiFromSegmentInThisEmail.add(fullKeyForDate);
          }
          oi.EndDate = oiKeyToMaxDate.containsKey(fullKeyForDate) ? oiKeyToMaxDate.get(fullKeyForDate) : oi.EndDate;
          toReturn.add(oi);
        }
      }
      return toReturn;
    }
}