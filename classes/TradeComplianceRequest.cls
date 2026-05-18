public class TradeComplianceRequest {

	public class Partners {
		public String address_1;
		public String city;
		public String ctry_code;
		public String name_1;
		public String ptnr_id;
		public String state_code;
		public Integer PartnerType;
	}

	public class Ems_exptx_itm {
		public String item_num;
	}

	public String exptx_num;
	public Integer exptx_type;
	public String sub_org;
	public String export_date;
	public String created_by;
	public String created_date;
	public List<Partners> Partners;
	public Ems_exptx_itm ems_exptx_itm;
	public String export_date_Field;
	public String created_date_Field;

	
	public static TradeComplianceRequest parse(String json) {
		return (TradeComplianceRequest) System.JSON.deserialize(json, TradeComplianceRequest.class);
	}
}