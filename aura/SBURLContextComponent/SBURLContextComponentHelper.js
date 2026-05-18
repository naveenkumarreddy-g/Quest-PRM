({
	getContextParams : function(helper) {
        var contextRef = {};
        var refRec = this.getURLContextParam("inContextOfRef");
		if(refRec !== "") {
			contextRef = this.parseURLContextRef(refRec);
		}
        return contextRef;
	},
    getURLContextParam : function(name) {
		name = name.replace(/[\[]/, '\\[').replace(/[\]]/, '\\]');
		var regex = new RegExp('[\\?&]' + name + '=([^&#]*)');
		var results = regex.exec(location.search);
		return results === null ? '' : decodeURIComponent(results[1].replace(/\+/g, ' '));
	},
    parseURLContextRef : function(refRec) {
        var contextRef = {};
        try {
			var decodedRefRec = decodeURIComponent(refRec);
			var base64RefRec = decodedRefRec.substring(2,decodedRefRec.length);
			var refRecJSONStr = atob(base64RefRec);
			var refRecJSON = JSON.parse(refRecJSONStr);
			contextRef.refContextId = refRecJSON.attributes.recordId;
            contextRef.refContextObject = refRecJSON.attributes.objectApiName;
            contextRef.refContextAction = refRecJSON.attributes.actionName;
            contextRef.refContextJSON = refRecJSON.state;
            contextRef.refContextType = refRecJSON.type;
		}
		catch(error) {
			console.log(error);
		}
        return contextRef;
	}
})