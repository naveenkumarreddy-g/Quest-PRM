@isTest(seeAllData=false)
public class PickSlipEmailLogoControllerTest {
	static testmethod void validateOne_Identity_Logo_URL(){
        PickSlipEmailLogoController objPSEC = new PickSlipEmailLogoController();
        objPSEC.getOne_Identity_Logo_URL();
    }
}