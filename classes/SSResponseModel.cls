global class SSResponseModel extends SSBaseModel {
    global Integer totalRecords {set; get;}
    global Integer recordsProcessed {set; get;}
    global Integer recordsFailed {set; get;}
    global Map<String, List<String>> data;
    global List<SSErrorModel> errors {set; get;}
}