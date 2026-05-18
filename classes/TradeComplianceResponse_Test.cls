@IsTest
public class TradeComplianceResponse_Test {
    public static String json = '{'+
            '  \"SLElem\": ['+
            '    {'+
            '      \"SLStruct\": {'+
            '        \"SLAttrib\": ['+
            '          {'+
            '            \"IsNull\": \"string\",'+
            '            \"Value\": \"string\"'+
            '          }'+
            '        ]'+
            '      }'+
            '    }'+
            '  ]'+
            '}';
    static testMethod void testParse() {

        TradeComplianceResponse obj = TradeComplianceResponse.parse(json);
        System.assert(obj != null);
    }
}