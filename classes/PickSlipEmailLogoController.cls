public class PickSlipEmailLogoController {
	private final String logoURL;
    
    public PickSlipEmailLogoController() {
		String docId = [SELECT Id FROM Document WHERE DeveloperName = 'One_Identity_Logo']?.Id;
        
		logoURL = URL.getOrgDomainURL().toExternalForm() + '/servlet/servlet.ImageServer' +
            		'?id=' + docId + 
            		'&oid=' + UserInfo.getOrganizationId();
	}
    
    public String getOne_Identity_Logo_URL() {
		return logoURL;
	}
}