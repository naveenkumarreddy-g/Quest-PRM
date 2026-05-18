/*
 * Name: CreateQuoteController
 * Type: Apex Class
 * Test Class: CreateQuoteControllerTest
 * Description:  Controller class to create quote from opportunity
 * Change History:
 *=========================================================================================================
 * Version     Author               Date  Modified              Description
 * 1.0         Quest                11/01/2018              1. Initial Version created
 * 2.0         Acxiom               08/01/2026              1. Added Quote End Date input
 */
public class CreateQuoteController {

    private final Opportunity o;
    public Date endDate { get; set; }
    public Boolean hasError { get; private set; }
    
    // Constructor - this only really matters if the autoRun function doesn't work right
    public CreateQuoteController(ApexPages.StandardController stdController) {
        this.o = (Opportunity)stdController.getRecord();
        endDate = System.today().addYears(1).addDays(-1);
        hasError = false;
    }
    
    public String getFormattedStartDate() {
        Datetime dt = Datetime.newInstance(System.today(),Time.newInstance(0, 0, 0, 0));
    	return dt.format('MMM dd, yyyy');
    }
    
    public String getFormattedEndDate() {
        if (endDate == null) return null;
        Datetime dt = Datetime.newInstance(endDate,Time.newInstance(0, 0, 0, 0));
    	return dt.format('MMM dd, yyyy');
    }
    
    public String getFormattedDealTerm() {
        if (endDate == null) return null;
        Date start = System.today();

        // Inclusive: count both start and end days
        Date endInclusive = endDate.addDays(1);
    
        if (endInclusive <= start) {
            return '0 days';
        }
    
        Integer years = 0;
        Integer months = 0;
    
        // Move a cursor from start toward endInclusive
        Date cursor = start;
    
        // Count whole years
        while (cursor.addYears(1) <= endInclusive) {
            cursor = cursor.addYears(1);
            years++;
        }
    
        // Count whole months
        while (cursor.addMonths(1) <= endInclusive) {
            cursor = cursor.addMonths(1);
            months++;
        }
    
        // Remaining days
        Integer days = cursor.daysBetween(endInclusive);
    
        // Build output with hide-zero + singular/plural
        List<String> parts = new List<String>();
        if (years > 0) parts.add(years + ' ' + (years == 1 ? 'year'  : 'years'));
        if (months > 0) parts.add(months + ' ' + (months == 1 ? 'month' : 'months'));
        if (days > 0) parts.add(days + ' ' + (days == 1 ? 'day'   : 'days'));
    
        return parts.isEmpty() ? '0 days' : String.join(parts, ', ');
    }
    
    /**
     * This action is invoked on page load. It checks if the opportunity meets all the criteria for quote creation
     *
     * @param  None
     * @return  PageReference to the record from where the action originated
     */
    public PageReference generateQuote()
    {
        hasError = false;
        try{
            String oppId = ApexPages.currentPage().getParameters().get('id');
            system.debug('generateQuote oppty id ' + oppId);
            
            Opportunity opty = [select id,name, SBQQ__RenewedContract__c,SBQQ__Renewal__c from opportunity where id = :oppId limit 1];
            oppId = oppId == null ? o.Id : oppId;
            System.debug('\n oppId=='+oppId +', opty: '+opty);
            if(opty != null && opty.SBQQ__Renewal__c){
                boolean ret = CreateQuote.newRenewalQuote(oppId);
                if (!ret)
                {
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, CreateQuote.errorMsg));
                    return null;
                }
                else
                    return goBack();
            }
            else
            {
                boolean ret = CreateQuote.newQuote(oppId, endDate);
                if (!ret)
                {
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, CreateQuote.errorMsg));
                    return null;
                }
                
                // Redirect the user back to the original page
                PageReference pageRef = new PageReference('/' + CreateQuote.quoteId);
                pageRef.setRedirect(true);
                return pageRef;
            }
        } catch (Exception e) {
            ApexPages.addMessage(new ApexPages.Message(
                ApexPages.Severity.ERROR, e.getMessage()
            ));
            hasError = true;
            return null;
        }
    }
    
    public pagereference goBack() {
        String oppId = ApexPages.currentPage().getParameters().get('id');
        Pagereference pg =  new Pagereference('/'+oppId);
        pg.setRedirect(true);
        return pg;
    }


}