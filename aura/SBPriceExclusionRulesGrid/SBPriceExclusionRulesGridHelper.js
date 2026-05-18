/**
 * Created by hmudunuri on 7/26/20.
 */

({
    getData : function(cmp) {
        var action = cmp.get('c.queryPriceExclusionRules');
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var rows = response.getReturnValue();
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

        var action = cmp.get('c.queryPriceExclusionRuleEntries');
        action.setParams({ priceRuleId : recordId });
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            var rows = [];
            if (state === "SUCCESS") {
                rows = response.getReturnValue();


                for (var i = 0; i < rows.length; i++) {
                    var row = rows[i];
                    // checking if any priceList related data in row
                    if (row.Price_List__c) {
                        row.Price_Book__c = row.Price_List__r.Name;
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
    }
});