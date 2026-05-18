({
    doInit : function(cmp) {
        var row = cmp.get('v.row');
        var col = cmp.get('v.column');
        var key = cmp.get('v.key');
     
        console.log('col[key]', col[key]);
        
        if (row.hasOwnProperty(col[key])) {
            cmp.set('v.value', row[col[key]]);
            cmp.set('v.previousValue', row[col[key]]);
        }

        if (col.type=='productLabel') {
            var indent = 0;
            
            if (col.hasOwnProperty('levelKey')) {
                var key = col.levelKey;
                if (row.hasOwnProperty(key)) {
                    indent = row[key];
                }
            }

            cmp.set('v.indent', indent);
        }
        
        if (col.type == 'editable' && col.hasOwnProperty('editKey')) {
            var key = col.editKey;
            if (row.hasOwnProperty(key)) {
                var showEdit = row[key];
                cmp.set('v.showEdit', showEdit);
            }
        }
        
    },
    
    clearOverride: function(cmp) {
        cmp.set('v.value', '');
    },

    commitValue: function(cmp) {
        cmp.set('v.previousValue', cmp.get('v.value')); 
        cmp.set('v.changeType', 'none'); 
    },

    getData: function(cmp, event, helper, all) {
        var _self = this;

        helper.handleChanges(cmp);

        var val = cmp.getValue(cmp);

        return {
            recordId: cmp.getRecordId(cmp),
            override: String((val != null ? val : '')),
            action: cmp.get('v.changeType')
        };

    },
    getRecordId: function(cmp) {
        return cmp.get('v.row').recordId;
    },
    getValue : function(cmp) {
        return cmp.get('v.value');
    }
})