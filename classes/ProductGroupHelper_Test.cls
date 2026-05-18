@isTest (seealldata=false)
public class ProductGroupHelper_Test {
    
    public class WebServiceMockImpl implements WebServiceMock
    {        
        public final String[] CUSTOM_FIELD_FULL_NAMES = new String[] {'AccountTeamMember.Product_Group__c'};
            
		public void doInvoke(
                Object stub,
                Object request,
                Map<String, Object> response,
                String endpoint,
                String soapAction,
                String requestName,
                String responseNS,
                String responseName,
                String responseType
            ) {
                
                if (request instanceof MetadataService.readMetadata_element) {
                    response.put('response_x', readResponse(request));
                } else if (request instanceof MetadataService.updateMetadata_element) {
                    response.put('response_x', updateResponse(request));
                } else if (request instanceof MetadataService.upsertMetadata_element) {
                    response.put('response_x', upsertResponse(request));
                } else {
                    System.assert(false, 'Unexpected request ' + request);
                }
            }
        
        // Implements couple of requests
        private  MetadataService.IReadResponseElement readResponse(Object request) {
            
            MetadataService.readMetadata_element r = (MetadataService.readMetadata_element) request;
            
            if (r.type_x == 'CustomField') {
                
                MetadataService.ReadCustomFieldResult result = new MetadataService.ReadCustomFieldResult();
                result.records = new MetadataService.CustomField[] {
                    createProducGroupField()};
                            
                            MetadataService.readCustomFieldResponse_element responseElement = new MetadataService.readCustomFieldResponse_element();
                responseElement.result = result;
                
                return responseElement;
                
            } else {
                
                System.assert(false, 'Unexpected read type ' + r.type_x);
                return null;
            }
        }
        
        public  MetadataService.CustomField createProducGroupField() {
            
            MetadataService.CustomField f = new MetadataService.CustomField();
            f.type_x = String.valueOf(DisplayType.string);
            f.fullName = CUSTOM_FIELD_FULL_NAMES[0];
            f.label = 'Product Group';
            f.length = 80;
            f.encrypted = false;

            
            f.valueSet = new MetadataService.ValueSet();
        MetadataService.ValueSet vs = f.valueSet;
            
            vs.valueSetDefinition = new MetadataService.ValueSetValuesDefinition();
        MetadataService.ValueSetValuesDefinition vsd = vs.valueSetDefinition;
            
            vsd.value = new List<MetadataService.CustomValue>();
        List<MetadataService.CustomValue> picklistValues = vsd.value;
            
            MetadataService.CustomValue v1 = new metadataservice.customValue();
            v1.fullName = 'testValue';
            v1.description = 'testValue';
            v1.label = 'testValue';
            v1.isActive = true;
            v1.default_x = false;
            picklistValues.add(v1);

            
            return f;
        }
        
        // Does nothing except return success
        private MetadataService.updateMetadataResponse_element updateResponse(Object request) {
            
            MetadataService.SaveResult result = new MetadataService.SaveResult();
            result.success = true;
            
            MetadataService.updateMetadataResponse_element responseElement = new MetadataService.updateMetadataResponse_element();
            responseElement.result = new MetadataService.SaveResult[] {result};
                
                return responseElement;
        }
        
        // Does nothing except return success
        private MetadataService.upsertMetadataResponse_element upsertResponse(Object request) {
            
            MetadataService.UpsertResult result = new MetadataService.UpsertResult();
            result.success = true;
            
            MetadataService.upsertMetadataResponse_element responseElement = new MetadataService.upsertMetadataResponse_element();
            responseElement.result = new MetadataService.UpsertResult[] {result};
                
                return responseElement;
        }
    }
    
	@IsTest
	private static void test1()
	{	
    	// Null Web Service mock implementation
        System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl());
        
        // Only required to workaround a current code coverage bug in the platform
        MetadataService metaDataService = new MetadataService();
        
        // Invoke operations     
        test.starttest();
        
        Product_group__c p = new product_group__c(name = 'test group', isactive__c = true);
        insert p;
        

        MetadataService_PopulatePicklist.accountTeam_ProductGroups();
            
        test.stoptest();
	} 
 
    @isTest
    private static void testOther()
    {
    	// Null Web Service mock implementation
        System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl());
        
        // Only required to workaround a current code coverage bug in the platform
        MetadataService metaDataService = new MetadataService();
        
        test.startTest();
        
        Product_Group__c pr = new Product_Group__c();
        pr.Name = 'prodGroup';
        pr.Name__c = 'prodGroup';
        insert pr;
        
        Map<Id, Product_Group__c> productGroupMap = new map<id, product_group__c>([select id, name, name__c from product_group__c]);
        ProductGroupHelper.validateDelete(productGroupMap);
        
        ProductGroupHelper.restrictUnDelete(productGroupMap.values());
        
        test.stoptest();
    }

}