global class TradeComplianceResponse {

    global Integer statusCode{get;set;}
    global String message{get;set;}

    global List<SLElem> SLElem;

    global class SLElem {
        public SLStruct SLStruct;
    }

    global class SLStruct {
        public List<SLAttrib> SLAttrib;
    }

    global class SLAttrib {
        public String IsNull;
        public String Value;
    }


    global static TradeComplianceResponse parse(String json) {
        return (TradeComplianceResponse) System.JSON.deserialize(json, TradeComplianceResponse.class);
    }
}