/**
 * Created by hmudunuri on 7/26/20.
 */
({
    getData : function(cmp) {
        var action = cmp.get('c.queryCurrencyRates');
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var rows = response.getReturnValue();
                for (var i = 0; i < rows.length; i++) {
                    var row = rows[i];
                    // checking if any priceList related data in row
                    if (row.Target_Price_Book__c) {
                        row.Target_Price_Book__c = row.Target_Price_Book__r.Name;
                    }
                    if (row.Source_Currency_Code__c) {
                        row.Source_Currency_Code__c = 'USD';
                    }
                }
                // setting formatted data to the datatable
                cmp.set('v.mydata', rows);
            } else if (state === "ERROR") {
                var errors = response.getError();
                console.error(errors);
            }
        }));
        $A.enqueueAction(action);
    },
    getChildData : function(cmp,recordId) {

        cmp.set('v.myChildData', []);

        var action = cmp.get('c.queryCurrencyRateEntries');
        action.setParams({ rateId : recordId });
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();

            var rows = [];
            if (state === "SUCCESS") {
                rows = response.getReturnValue();

                for (var i = 0; i < rows.length; i++) {
                    var row = rows[i];
                    // checking if any priceList related data in row
                    if (row.Price_Book__c) {
                        row.Price_Book__c = row.Price_Book__r.Name;
                    }
                    if (row.Currency_Rate__c) {
                        row.Currency_Rate__c = row.Currency_Rate__r.Name;
                    }
                }


            } else if (state === "ERROR") {
                var errors = response.getError();
                console.error(errors);
            }

            // setting formatted data to the datatable
            cmp.set('v.myChildData', rows);

        }));
        $A.enqueueAction(action);
    },
    sortData: function (cmp, fieldName, sortDirection) {
        var data = cmp.get("v.mydata");
        var reverse = sortDirection !== 'asc';
        //sorts the rows based on the column header that's clicked
        data.sort(this.sortBy(fieldName, reverse))
        cmp.set("v.mydata", data);
    },
    sortBy: function (field, reverse, primer) {
        var key = primer ?
            function(x) {return primer(x[field])} :
            function(x) {return x[field]};
        //checks if the two rows should switch places
        reverse = !reverse ? 1 : -1;
        return function (a, b) {
            return a = key(a), b = key(b), reverse * ((a > b) - (b > a));
        }
    },
    validateRateEntry: function(cmp, reqData, callback) {
        let action = cmp.get('c.validateCurrencyRateEntry');
        action.setParams({
            "requestData": reqData
        });
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                let res = response.getReturnValue();
                callback(res);
            } else if (state === "ERROR") {
                let errors = response.getError();
                console.error(errors);
                cmp.set('v.isModalSpinner', false);
            }
        }));
        $A.enqueueAction(action);
    }
});