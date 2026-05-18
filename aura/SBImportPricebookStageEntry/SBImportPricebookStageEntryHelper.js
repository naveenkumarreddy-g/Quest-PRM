({
    showSpinner : function(component) {
        component.set("v.IsSpinner", true);
    },
    hideSpinner : function(component) {
        component.set("v.IsSpinner", false);
    },
    hideModal : function (component, event, helper) {
        component.set('v.isOpen', false);
        component.set('v.isShowFileUpload', true);
        component.set('v.isShowTable', false);
        component.set("v.isMainModalOpen", true);
        component.set("v.isModalOpen", false);
        var eUrl= $A.get("e.force:navigateToURL");
        var allId = component.get("v.allListId");
        if(!allId || allId.trim().length <= 0){
            allId = 'Recent';
        }
        eUrl.setParams({
            "url": '/lightning/o/Pricebook_Entry_Stage__c/list?filterName='+allId
        });
        eUrl.fire();
    },
    showModal : function (component, event, helper) {
        component.set('v.isOpen', true);
        component.set('v.isShowFileUpload', true);
    },
    showTable: function (component, event, helper, excelFileData) {

        let tableData = [];
        let tableDraftVal = [];
        for(let i=1;i<excelFileData.length;i++){
            let excelFileDataObj = excelFileData[i];
            let tableDataObj = {Id: ''+(i-1)};
            for(let j=0;j<excelFileDataObj.length;j++){
                tableDataObj[excelFileData[0][j]] = excelFileData[i][j];
                if(excelFileData[0][j] == 'Price Book Name' && i == 1){
                    tableDraftVal.push({
                        'Price Book Name' : excelFileData[i][j]
                    });
                }
            }
            tableData.push(tableDataObj);
        }
        console.log(tableData);
        component.set('v.draftValues', tableDraftVal);
        component.set('v.tableCols', [
            { label: 'Price Book Name', fieldName: 'Price Book Name', type: 'text',editable : 'true'},
            { label: 'Product Code', fieldName: 'Product Code', type: 'text',editable : 'true'},
            { label: 'Effective Start Date', fieldName: 'Effective Start Date', type: 'date-local',editable : 'true'},
            { label: 'Price', fieldName: 'Price', type: 'number', editable : 'true'}
        ]);
        component.set('v.tableData', tableData);
        component.set('v.isShowFileUpload', false);
        component.set('v.isShowTable', true);

    },
    handleSavePricebookStageEntry: function (component, event, helper) {
        debugger;
        helper.showSpinner(component);
        let draftValues = event.getParam('draftValues');
        let changedTableDataMap = {};
        for(let i=0;i<draftValues.length;i++){
            changedTableDataMap[draftValues[i].Id] = draftValues[i];
        }
        let finalTableData = [];
        let tableData = component.get('v.tableData');
        for(let j=0;j<tableData.length;j++){
            let tableDataObj = tableData[j];
            if(changedTableDataMap[tableDataObj.Id]){
                var drafValuesForRow = changedTableDataMap[tableDataObj.Id];
                for (var key in drafValuesForRow) {
                    if (drafValuesForRow.hasOwnProperty(key)) {
                        tableDataObj[key] = drafValuesForRow[key];
                    }
                }  
            }
            finalTableData.push(tableDataObj);
        }
        debugger;
		component.set("v.finalTableData", finalTableData);
        var action = component.get("c.checkForDuplicates");
        let reqObj = {
            pricebookStageEntries : finalTableData
        }
        action.setParams({ jsonStr : JSON.stringify(reqObj)});
        action.setCallback(this, function(response){
            helper.hideSpinner(component);
            var state = response.getState();
            if (state === "SUCCESS") {
                var res = JSON.parse(response.getReturnValue());
                console.log(res);
                if(res && res.length > 0){
                    component.set("v.isMainModalOpen", false);
                    component.set("v.isModalOpen", true);
                    component.set("v.duplicateData", res);
                }else{
                    helper.createEntries(component, event, helper);
                }
            }else{
                helper.createEntries(component, event, helper);
            }  
        });
        $A.enqueueAction(action);
        
    },
    createEntries: function(component, event, helper){
        helper.showSpinner(component);
        var finalTableData = JSON.parse(JSON.stringify(component.get("v.finalTableData")));
        console.log(finalTableData);
        var action = component.get("c.createPricebookStageEntry1");
        let reqObj = {
            pricebookStageEntries : finalTableData
        }
        action.setParams({ jsonStr : JSON.stringify(reqObj)});
        action.setCallback(this, function(response){
            helper.hideSpinner(component);
            var state = response.getState();
            if (state === "SUCCESS") {
                var res = JSON.parse(response.getReturnValue());
                if(res.status){
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Success!",
                        "type": 'success',
                        "message": 'New Records Created Successfully'
                    });
                    toastEvent.fire(); 
                    component.set('v.isOpen', false);
                    component.set('v.isShowFileUpload', true);
                    component.set('v.isShowTable', false);
                    helper.hideModal(component, event, helper);
                }else{
                    var failedRecords = res.failedRecords;
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "mode": "sticky",
                        "title": "Error!",
                        "type": 'error',
                        "message": res.failedMsg
                    });
                    toastEvent.fire(); 
                }
            }else if (state === "ERROR"){
                var errors = response.getError();
                if(errors) {
                    if (errors[0] && errors[0].message) {
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "mode": "sticky",
                            "title": "Error!",
                            "type": 'error',
                            "message": errors[0].message
                        });
                        toastEvent.fire(); 
                    }
                }else {
                }
            }  
        });
        $A.enqueueAction(action);
    },
    downloadSampleFile:function(component, event, helper){
        var wb = XLSX.utils.book_new();
        wb.Props = {
            Title: "Sample File",
            Subject: "Sample File",
            Author: "Docmation",
            CreatedDate: new Date(2017,12,19)
        };
        wb.SheetNames.push("Test Sheet");
        var ws_data = [
                ['Price Book Name' , 'Product Code', 'Effective Start Date', 'Price'],
                ['NAM USD RETAIL PRICING' , 'TOD-TOD-PB', '2021-01-28', '10']
            ];
        var ws = XLSX.utils.aoa_to_sheet(ws_data);
        wb.Sheets["Test Sheet"] = ws;
        var wbout = XLSX.write(wb, {bookType:'xlsx',  type: 'binary'});
        function s2ab(s) { 
            var buf = new ArrayBuffer(s.length); //convert s to arrayBuffer
            var view = new Uint8Array(buf);  //create uint8array as viewer
            for (var i=0; i<s.length; i++) view[i] = s.charCodeAt(i) & 0xFF; //convert to octet
            return buf;    
        }
        saveAs(new Blob([s2ab(wbout)],{type:"application/octet-stream"}), 'SampleImportFile.xlsx');
    }
    
})