({
    getOverrideData : function(cmp) {
        var data = cmp.get('v.data');

        var comps = cmp.find('edit-cell');

        console.log(comps.length);
        console.log('instance of', comps instanceof Array);
        var result = [];
        if (comps instanceof Array) {
            for (var c in comps) {
                var com = comps[c];
                var cellData= com.getData();
                if (cellData.action != 'none') {

                    if (cellData.action == 'delete') {
                        cellData.override = '-1';
                    }

                    result.push(cellData);
                }
            }
        } else {
            var cellData= comps.getData();
            if (cellData.action != 'none') {
                if (cellData.action == 'delete') {
                    cellData.override = '-1';
                }
                result.push(cellData);
            }
        }   

        return result;
    },

    commitValues: function(cmp) {
        var data = cmp.get('v.data');

        var comps = cmp.find('edit-cell');

        for (var c in comps) {
            var com = comps[c];
            com.commitValue();
        }
    },

    clearOverrides: function(cmp) {
        var data = cmp.get('v.data');

        var comps = cmp.find('edit-cell');

        for (var c in comps) {
            var com = comps[c];
            com.clearOverride();
        }
    },


    calculate: function() {

    }
})