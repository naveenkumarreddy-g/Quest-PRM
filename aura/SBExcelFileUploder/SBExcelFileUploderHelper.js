({
    disableExcelInput: function(cmp) {
        cmp.set("v.disabled", true);
        cmp.set("v.isLoading", true);
    },

    enableExcelInput: function(cmp) {
        cmp.set("v.disabled", false);
        cmp.set("v.isLoading", false);
    },

    importTableAndThrowEvent: function(cmp, evt, helper) {
        evt.stopPropagation();
        evt.preventDefault();
        try {
            const file = helper.validateFile(cmp, evt);
            helper.readExcelFile(file)
                .then($A.getCallback(excelFile => {
                    helper.throwSuccessEvent(cmp, excelFile);
                }))
                .catch($A.getCallback(exceptionMessage => {
                    helper.throwExceptionEvent(cmp, exceptionMessage);

                }))
                .finally($A.getCallback(() => {
                    helper.enableExcelInput(cmp);
                }))
        } catch (exceptionMessage) {
            helper.throwExceptionEvent(cmp, exceptionMessage);
            helper.enableExcelInput(cmp);
        }
    },

    validateFile: function(cmp, evt) {
        const files = evt.getSource().get("v.files");
        if (!files || files.length === 0 || $A.util.isUndefinedOrNull(files[0])) {
            throw cmp.get("v.messageNoFileSpecified");
        }

        const file = files[0];
        const fileSizeThreshold = cmp.get("v.fileSizeThreshold");
        if (file.size > fileSizeThreshold) {
            throw (cmp.get("v.messageFileSizeExceeded") + ': ' + fileSizeThreshold + 'b');
        }
        return file;
    },

    readExcelFile: function(file) {
        return new Promise(function (resolve, reject) {
            const fileReader = new FileReader();
            fileReader.onload = event => {
                let filename = file.name;
                let binary = "";
                new Uint8Array(event.target.result).forEach(function (byte) {
                    binary += String.fromCharCode(byte);
                });

                try {
                    resolve({
                        "fileName": filename,
                        "xlsx": XLSX.read(binary, {type: 'binary', header: 1,dateNF : 'yyyy-mm-dd'})
                    });
                } catch (error) {
                    reject(error);
                }
            };
            fileReader.readAsArrayBuffer(file);
        });
    },

    throwExceptionEvent: function(component, message) {
        const errorEvent = component.getEvent("onImport");
        errorEvent.setParams({
            "type": "ERROR",
            "message": message
        });
        errorEvent.fire();
    },

    throwSuccessEvent: function(component, parsedFile) {
        const successEvent = component.getEvent("onImport");
        var sheetName = parsedFile.xlsx.SheetNames[0];
        var sheetData = this.readSheet(component,parsedFile.xlsx.Sheets[sheetName]);
        successEvent.setParams({
            "type": "SUCCESS",
            "fileName": parsedFile.fileName,
            "table": sheetData
        });
        successEvent.fire();
    },
    readSheet: function(component, sheet){
        debugger;
        var result = [];
        var row;
        var rowNum;
        var colNum;
        var range = XLSX.utils.decode_range(sheet['!ref']);
        for(rowNum = range.s.r; rowNum <= range.e.r; rowNum++){
           row = [];
            for(colNum=range.s.c; colNum<=range.e.c; colNum++){
               var nextCell = sheet[
                  XLSX.utils.encode_cell({r: rowNum, c: colNum})
               ];
               if( typeof nextCell === 'undefined' ){
                  row.push(void 0);
               } else row.push(nextCell.w);
            }
            result.push(row);
        }
        return result;
    }
})