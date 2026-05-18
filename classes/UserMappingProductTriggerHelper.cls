/* 
####################################
Developer Name : Linnae Wright
Description: Trigger helper for user mapping products, rollup product fields to SRC header
ITSM#/Project Name: Territory Management enhancements.
Test Class Name: UserMappingProductTriggerHelper_Test
Referenced in : UserMappingProductTrigger  
Reviewed By:
####################################
*/

public class UserMappingProductTriggerHelper {

    public void doProductRollup(List<User_Mapping_Product__c> umps)
    {
        //Get the SRC IDs from the UMPs that were modified
        List<Id> theIDs = new List<Id>();
        for (User_Mapping_Product__c ump : umps)
        {
            theIDs.add(ump.Sales_Rep_Configuration__c);
        }
        
        system.debug('*** ldw the ids ' + theIDs);
        
        //Get the SRCs and related products for all those IDs
        List<Sales_Rep_Configuration__c> theSRCs = [select id, sales_rep_name__c, rollup_products_primary__c, rollup_products_nonprimary__c, rollup_business_units__c,
                                                    		(select id, PG_Name__c, PI_Primary__c, product_group__r.Organization__c from user_mapping_products__r) 
                                                    from sales_rep_configuration__c where id in :theIDs];
        
        system.debug('*** ldw the srcs ' + theSRCs);
        
        //For each SRC, concatenate the list of product names
        for (Sales_Rep_Configuration__C src : theSRCs)
        {
            system.debug('*** ldw the src ' + src);
            
			if (src.user_mapping_products__r == null || src.User_Mapping_Products__r.size() == 0)
            {
                src.rollup_products_nonprimary__c = '';
                src.Rollup_Products_NonPrimary__c = '';
                src.Rollup_Business_Units__c = '';
                system.debug('*** ldw setting to rollups null');
            }
            else
            {
                system.debug('*** ldw the src products ' + src.user_mapping_products__r);
                
                Set<string> valP = new set<string>();
                Set<string> valNP = new set<string>();
				Set<string> valBU = new set<string>();
                
                for (User_Mapping_Product__c u : src.user_mapping_products__r)
                {
                    //Have 2 rollup fields for primary & non-primary (which they said was primary blank or primary ALL)
                    if (u.PI_Primary__c == null || u.PI_Primary__c == '')
                    {
                     	valNP.add(u.PG_Name__c);   
    	                system.debug('*** ldw adding non primary val ' + u.PG_Name__c);
                    }
                    else
                    {
                        valP.add(u.PG_Name__c);
	                    system.debug('*** ldw adding primary val ' + u.PG_Name__c);
                    }
                    if (u.Product_Group__c != null)
                    {
                    	valBU.add(u.Product_Group__r.Organization__c);
	                    system.debug('*** ldw adding BU val ' + u.Product_group__r.Organization__c);
                    }
                }
                
                //Set non-primary field
                List<string> listVal = new list<string>(valNP);
                listVal.sort();
                src.rollup_products_nonprimary__c = string.join(listVal, '; ');
                system.debug('*** ldw setting NP to val ' + valNP);
                
                //Set primary field
                listVal = new list<string>(valP);
                listVal.sort();
                src.rollup_products_primary__c = string.join(listVal, '; ');
                system.debug('*** ldw setting P to val ' + valNP);

                //Set BU field
                listVal = new list<string>(valBU);
                listVal.sort();
                src.Rollup_Business_Units__c = string.join(listVal, '; ');
                system.debug('*** ldw setting BU to val ' + valBU);
                
            }
        }
        
        //Update the records
        system.debug('*** ldw updating records');
        update theSRCs;
    }
}