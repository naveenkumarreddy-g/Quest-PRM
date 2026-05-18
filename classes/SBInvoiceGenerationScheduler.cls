global class SBInvoiceGenerationScheduler implements Schedulable {

    global void execute(SchedulableContext sc) {
        SBInvoicePDFGenerationBatch batch = new SBInvoicePDFGenerationBatch();
        Database.executeBatch(batch, 1);
    }
}