global class SSErrorModel {
    global String errorCode {set; get;}
    global String source {set; get;}
    global String data {set; get;}
    global String errorDescription {set; get;}
    
    global SSErrorModel(){
        
    }
    
    global SSErrorModel(String errorCode, String source, String data, String errorDescription){
        this.errorCode = errorCode;
        this.source = source;
        this.data = data;
        this.errorDescription = errorDescription;
    }
}