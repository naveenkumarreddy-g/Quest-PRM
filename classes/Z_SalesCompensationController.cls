//Test class Z_SalesCompensationTest

public class Z_SalesCompensationController {
    
    private string deprecated;

    public String getDeprecated() {
        return this.deprecated;
    }

    public Z_SalesCompensationController() {
        this.deprecated = ApexPages.currentPage().getParameters().get('deprecated');
    }

}