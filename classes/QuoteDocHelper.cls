public class QuoteDocHelper {
    //Test class: QuoteDocTest

    public static void generateQuoteDocLineNumber(Id QuoteId){
                
        List<SBQQ__QuoteLine__c> li = [select id,QuoteDoc_Line_Number__c,Swapped_To_is_null__c,name, SBQQ__ProductCode__c, SBQQ__Number__c,SBQQ__OptionType__c,is_Component__c,component_or_Maintenance__c,
            SBQQ__Quote__r.Show_Components_in_PDF__c,Quote_Line_Type__c,SBQQ__Quote__r.is_Renewal_Quote__c, SBQQ__Quote__r.is_Renewal_Show_Comp__c,
            SBQQ__Renewal__c,Renewal_Show_Comp_lines__c,SBQQ__Quote__r.Hide_Components_from_PDF__c,SBQQ__HasConsumptionSchedule__c,SBQQ__RequiredBy__c,SBQQ__ChargeType__c ,SBQQ__BillingType__c ,MC_Payment__c from SBQQ__QuoteLine__c where SBQQ__Quote__c =: QuoteId  order by SBQQ__SegmentLabel__c ASC ,SBQQ__Number__c ASC,SBQQ__SegmentIndex__c ASC ];
        integer lnum =1;
        for(SBQQ__QuoteLine__c ql : li){
            if(
                !(ql.SBQQ__Quote__r.Show_Components_in_PDF__c && (ql.Quote_Line_Type__c == 'Maintenance' || ql.Swapped_To_is_null__c == false)) &&
                !(ql.SBQQ__Quote__r.Hide_Components_from_PDF__c && (ql.component_or_Maintenance__c == true || ql.Swapped_To_is_null__c == false)) &&
                !(ql.SBQQ__Quote__r.is_Renewal_Show_Comp__c && (ql.Renewal_Show_Comp_lines__c == false))
            ){
                ql.QuoteDoc_Line_Number__c=lnum;
                lnum++;        
            }
            else
                ql.QuoteDoc_Line_Number__c= null;      
            
         //   if(ql.SBQQ__HasConsumptionSchedule__c && ql.SBQQ__OptionType__c != NULL && ql.SBQQ__ChargeType__c == 'Recurring' && ql.SBQQ__BillingType__c == 'Arrears' ){                
              if((ql.SBQQ__HasConsumptionSchedule__c && ql.SBQQ__OptionType__c != NULL && ql.SBQQ__ChargeType__c == 'Recurring' && ql.SBQQ__BillingType__c == 'Arrears') || ql.SBQQ__ChargeType__c == 'Usage' ){                  
            	ql.MC_Payment__c= calcMCPayment(ql, li);
                system.debug('GK::QuoteDocHelper: MC Payment : '+ ql.MC_Payment__c + ' , QL: '+ql.Name);
            }
        }
        system.debug('GK-QuoteDocHelper::generateQuoteDocLineNumber: '+ li);
        if(li.size()>0)
        	update li;
    }
    public static string calcMCPayment(SBQQ__QuoteLine__c ql, List<SBQQ__QuoteLine__c> lines ){
        string billingtype = '';
        for(SBQQ__QuoteLine__c qline : lines){

            if(ql.SBQQ__RequiredBy__c == qline.SBQQ__RequiredBy__c && ql.Id != qline.Id && qline.SBQQ__OptionType__c == 'Related Product'){
               if(qline.SBQQ__ChargeType__c != 'One-Time')
                	billingtype = qline.SBQQ__BillingType__c;
               else
                   billingtype = 'Advance';

            }
        }  
        return billingtype;
    }
}