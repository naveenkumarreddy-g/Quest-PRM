public class UpdateRevenueLines {
    private string deprecated;

    public String getDeprecated() {
        return this.deprecated;
    }

    public UpdateRevenueLines() {
        this.deprecated = ApexPages.currentPage().getParameters().get('deprecated');
    }    
}