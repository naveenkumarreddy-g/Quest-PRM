public class LocationHelper {

    public static boolean locationTriggerFlag = false;
    
    @InvocableMethod(label='Set Location Name')
    public static List<FlowOutputs> setLocationName(List<FlowInputs> locationList)
    {
        List<FlowOutputs> retList = new List<FlowOutputs>();
        
        //Not all addresses will have state.  Country shouldn't be missing but may be if it comes from a lead.
        for (FlowInputs l : locationList)
        {
            system.debug('*** ldw setLocationName ' + l.street + ', ' + l.city + ', ' + l.state + ', ' + l.country + ', ' + l.zip);
            
            FlowOutputs f = new FlowOutputs();
            f.formattedAddress = getLocationName(l.street, l.city, l.state, l.country, l.zip);

            retList.add(f);
        }
        return retList;
    }
    
    public static string getLocationName(string street, string city, string stateName, string countryName, string zip)
    {
        string addr = '';
        
        if (street != null && street != '')  addr += street + ', ';
        if (city != null && city != '') addr += city + ', ';
        if (stateName != null && stateName != '') addr += stateName + ', ';
        if (zip != null && zip != '') addr += zip + ', ';
        if (countryName != null && countryName != '') addr += countryName;
        
        addr = addr.removeEnd(' ');
        addr = addr.removeEnd(',');
        addr = addr.left(80);
        
        return addr;        
    }
    
    public class FlowInputs
    {
        @InvocableVariable
        public string street= '';

        @InvocableVariable
        public string city = '';

        @InvocableVariable
        public string state = '';

        @InvocableVariable
        public string country = '';

        @InvocableVariable
        public string zip = '';
    }
    
    public class FlowOutputs
    {
        @invocableVariable
        public string formattedAddress = '';
    }
}