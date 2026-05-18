@IsTest
public class TradeComplianceRequest_Test {
	public static String json = '{'+
		'    \"exptx_num\": \"1-4ZB117W\",'+
		'    \"exptx_type\": 0,'+
		'    \"sub_org\": \"SBLORD101\",'+
		'    \"export_date\": \"2018-12-07T11:21:06.9594023Z\",'+
		'    \"created_by\": \"QUEST_B2B\",'+
		'    \"created_date\": \"2018-12-07T11:21:06.9594023Z\",'+
		'    \"Partners\": ['+
		'      {'+
		'        \"address_1\": \"7015 AC Skinner Pkwy\",'+
		'        \"city\": \"JACKSONVILLE\",'+
		'        \"ctry_code\": \"US\",'+
		'        \"name_1\": \"CANCER SPECIALIST OF NORTH FLORIDA\",'+
		'        \"ptnr_id\": \"1-FG3RGJ\",'+
		'        \"state_code\": \"FL\",'+
		'        \"PartnerType\": 0'+
		'      },'+
		'      {'+
		'        \"address_1\": \"7015 AC Skinner Pkwy\",'+
		'        \"city\": \"JACKSONVILLE\",'+
		'        \"ctry_code\": \"US\",'+
		'        \"name_1\": \"CANCER SPECIALIST OF NORTH FLORIDA\",'+
		'        \"ptnr_id\": \"1-FG3RGJ\",'+
		'        \"state_code\": \"FL\",'+
		'        \"PartnerType\": 1'+
		'      },'+
		'      {'+
		'        \"address_1\": \"7015 AC Skinner Pkwy\",'+
		'        \"city\": \"JACKSONVILLE\",'+
		'        \"ctry_code\": \"US\",'+
		'        \"name_1\": \"CANCER SPECIALIST OF NORTH FLORIDA\",'+
		'        \"ptnr_id\": \"1-FG3RGJ\",'+
		'        \"state_code\": \"FL\",'+
		'        \"PartnerType\": 2'+
		'      },'+
		'      {'+
		'        \"address_1\": \"7015 AC Skinner Pkwy\",'+
		'        \"city\": \"JACKSONVILLE\",'+
		'        \"ctry_code\": \"US\",'+
		'        \"name_1\": \"CANCER SPECIALIST OF NORTH FLORIDA\",'+
		'        \"ptnr_id\": \"1-FG3RGJ\",'+
		'        \"state_code\": \"FL\",'+
		'        \"PartnerType\": 3'+
		'      },'+
		'      {'+
		'        \"address_1\": \"4 Polaris Way\",'+
		'        \"city\": \"Aliso Viejo\",'+
		'        \"ctry_code\": \"US\",'+
		'        \"name_1\": \"Quest Software Inc.\",'+
		'        \"ptnr_id\": \"1-FG3RGJ\",'+
		'        \"state_code\": \"CA\",'+
		'        \"PartnerType\": 4'+
		'      }'+
		'    ],'+
		'    \"ems_exptx_itm\": { \"item_num\": \"1.1\" },'+
		'    \"export_date_Field\": \"07-Dec-2018 11:21:06\",'+
		'    \"created_date_Field\": \"07-Dec-2018 11:21:06\"'+
		'  }';
	static testMethod void testParse() {
		
		TradeComplianceRequest obj = TradeComplianceRequest.parse(json);
		System.assert(obj != null);
	}
}