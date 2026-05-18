global virtual class SSBaseModel {
    global String message;
    global Boolean status;
    global Boolean success;
    global String UsageResult;
    global virtual void setErrorMessage(String errorMsg) {
        this.message = errorMsg;    
    }

    global virtual String getErrorMessage() {
        return message;    
    }
    
    global virtual void setStatus(Boolean status) {
        this.status = status;    
    }

    global virtual Boolean getStatus() {
        return status;    
    }

    global virtual void setSuccess(Boolean success) {
        this.success = success;    
    }

    global virtual Boolean getSuccess() {
        return success;    
    }
    
}