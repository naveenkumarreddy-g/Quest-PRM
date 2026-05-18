global class CPQQuoteService {

	/**
	 * Quote Invocable Helper Methods 
	 */

	global class InvocableRequest {
		@InvocableVariable(label='Quote Id' required=true)
		global Id quoteId;
		@InvocableVariable(label='Service Action' description='The CPQ Quote Service action to Invoke' required=true)
		global string action; 
        @InvocableVariable(label='Document Id' description='The Document Id')
		global string documentId; 
	}

	global class InvocableResponse {
		@InvocableVariable(label='Message')
		global String message;
		@InvocableVariable(label='Success')
		global Boolean success;
		@InvocableVariable(label='Data')
		global String data;
	}

	@InvocableMethod(label='InvokeService')
	global static List<InvocableResponse> InvokeService(List<InvocableRequest> requests) {
		System.debug('CPQQuoteService.InvokeService :: requests = ' + requests);
		InvocableRequest req = requests[0];
		
		List<InvocableResponse> responses = new List<InvocableResponse>();
		InvocableResponse response = new InvocableResponse();

		if (req.action == 'CalculateTax') {
			return CPQQuoteService.CalculateTax(req.quoteId);
		} else if (req.action == 'GetVAT') {
			return CPQQuoteService.GetVAT(req.quoteId);
		} else if (req.action == 'PreApprovalActions') {
			return CPQQuoteService.InitPreApprovalActions(req.quoteId);
		} else if (req.action == 'SubmitForProcessing') {
			return CPQQuoteService.SubmitForOrderProcessing(req.quoteId);	
		} else if (req.action == 'SubmitQuoteDocumentForProcessing') {
			return CPQQuoteService.SubmitQuoteForProcessing(req.quoteId, req.documentId);	
		} else {		
			response.success = false;
			response.message = 'The selected action does not exist';
		}

		responses.add(response);
		return responses;
	}


	
	global static List<InvocableResponse> CalculateTax(Id quoteId) {
		
		List<InvocableResponse> responses = new List<InvocableResponse>();
		InvocableResponse response = new InvocableResponse();
		response.success = false;

		List<SBQQ__Quote__c> quotes = [SELECT Id, SBQQ__Status__c, Ship_To_Account__c, Bill_To_Account__c, Bill_To_Location__c,Bill_To_Location__r.SFDC_Location_Id__c,Ship_To_Location__r.SFDC_Location_Id__c, Ship_To_Location__c
										FROM SBQQ__Quote__c WHERE Id = :quoteId LIMIT 1];
		
		if (quotes.size() > 0) {
			SBQQ__Quote__c quote = quotes[0];

			// Check if the button is enabled
			List<Quote_Process__mdt> quoteProcess = [SELECT Get_Tax_Enabled__c FROM Quote_Process__mdt WHERE QuoteStatus__c = :quote.SBQQ__Status__c LIMIT 1];
			System.debug('Quote Process = ' + quoteProcess);
			if (quoteProcess.size()==1 && quoteProcess[0].Get_Tax_Enabled__c == true) {
			
				// check if the quote is locked
				if (!Approval.isLocked(quote.Id)) {
					// bill to or ship to
					system.debug('GKTax :'+quote);
					if (quote.Ship_To_Account__c != null && quote.Bill_To_Account__c != null && quote.Bill_To_Location__c != null  && quote.Ship_To_Location__c != null) {
						
                        // quote line count
						List<SBQQ__QuoteLine__c>  quoteLines = [SELECT Id FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c=:quote.Id LIMIT 1];
						
						if (quoteLines.size() > 0) {
							
							// call the tax update method
							CPQQuoteService.Response res = CPQQuoteService.TaxUpdate(quote.Id);
							response.success = res.success;
							if (res.success == true) {
								response.message = Label.Quote_Get_Tax_Info_Updated_Successfully;
							} else {
								response.message = res.message;
							}

						} else {
							// no quote lines message
							response.message = 'There are no quote lines on this quote, please add quote lines before calculating the tax';
						}
						
					} else {
                       string mg = '';
                        if (quote.Ship_To_Account__c == null || quote.Bill_To_Account__c == null)
							mg = 'Shipping Account and Billing Account cannot be null';
                        if (quote.Bill_To_Location__c == null  || quote.Ship_To_Location__c == null)
							mg = mg + '\n'+'Shipping Location, and Billing Location cannot be null';
                        response.message = mg;
					
					}
				} else {
					// quote is locked message	
					response.message = 'Quote has been submitted to Siebel successfully,No changes can be made';
				}
			} else {

				// button not enabled message
				response.message = Label.Quote_Get_Tax_Info_Not_Enabled_For_Status;
			}
		} else {
			// Error loading quote
			response.message = 'There was an error and the quote could not be loaded';
		}

		responses.add(response);
		return responses;
	}


	global static List<InvocableResponse> GetVAT(Id quoteId) {
		
		List<InvocableResponse> responses = new List<InvocableResponse>();
		InvocableResponse response = new InvocableResponse();


		List<SBQQ__Quote__c> quotes = [SELECT Id, SBQQ__Status__c, Ship_To_Account__c, Bill_To_Account__c,Bill_To_Location__c,Ship_To_Location__c
										FROM SBQQ__Quote__c WHERE Id = :quoteId LIMIT 1];
		if (quotes.size() > 0) {
			SBQQ__Quote__c quote = quotes[0];
			

			// Check if the button is enabled
			
			List<Quote_Process__mdt> quoteProcess = [SELECT Get_VAT_Enabled__c FROM Quote_Process__mdt WHERE QuoteStatus__c = :quote.SBQQ__Status__c LIMIT 1];

			if (quoteProcess.size()==1 && quoteProcess[0].Get_VAT_Enabled__c == true) {

				if (quote.Ship_To_Account__c != null && quote.Bill_To_Account__c != null && quote.Bill_To_Location__c != null  && quote.Ship_To_Location__c != null ) {	
					// call the tax update method
					CPQQuoteService.Response res = CPQQuoteService.VATUpdate(quote.Id);
					response.success = res.success;
					if (res.success == true) {
						response.message = Label.Quote_Get_VAT_Info_Updated_Successfully;
					} else {
						response.message = res.message;
					}

				} else {
					 string mg = '';
                        if (quote.Ship_To_Account__c == null || quote.Bill_To_Account__c == null)
							mg = 'Shipping Account and Billing Account cannot be null';
                        if (quote.Bill_To_Location__c == null  || quote.Ship_To_Location__c == null)
							mg = mg + '\n'+'Shipping Location, and Billing Location cannot be null';
                        response.message = mg;
				}
			} else {
				// button not enabled
				response.message = Label.Quote_Get_VAT_Info_Not_Enabled_For_Status;
			}
		} else {
			// Error loading quote
			response.message = 'There was an error and the quote could not be loaded';
		}


		responses.add(response);
		return responses;
	}

	
	global static List<InvocableResponse> InitPreApprovalActions(Id quoteId) {
		
		List<InvocableResponse> responses = new List<InvocableResponse>();
		InvocableResponse response = new InvocableResponse();

		CPQQuoteService.Response res = CPQQuoteService.PreApprovalActions(quoteId);
		response.success = res.success;
		if (res.success == false) {
			response.message = res.message;
		}

		responses.add(response);
		return responses;
	}
	
	global static List<InvocableResponse> SubmitForOrderProcessing(Id quoteId) {
		
		List<InvocableResponse> responses = new List<InvocableResponse>();
		InvocableResponse response = new InvocableResponse();
	
		CPQQuoteService.Response res = CPQQuoteService.SubmitForProcessing(quoteId);
		response.success = res.success;
		if (res.success == false) {
			response.message = res.message;
		}

		responses.add(response);
		return responses;
	}
    
    global static List<InvocableResponse> SubmitQuoteForProcessing(Id quoteId, Id documentId) {
		System.debug('SubmitQuoteForProcessing quoteId ::'+quoteId + ', documentId ::'+documentId);
		List<InvocableResponse> responses = new List<InvocableResponse>();
		InvocableResponse response = new InvocableResponse();
	
		CPQQuoteService.Response res = CPQQuoteService.SubmitQuoteDocumentForProcessing(quoteId, documentId);
		response.success = res.success;
		if (res.success == false) {
			response.message = res.message;
		}

		responses.add(response);
		return responses;
	}
    
    

	/**
	 * Generic Service Response
	 */
	global class Response {
		webService Boolean success;
		webService String message;
		webService Boolean updated;
		webService String data;
	}

	webService static Response VATUpdate(Id quoteId) {

		Response result = new Response();
		result.success = false;

		VatApi vatapi = new VatApi();
		VatApi.Response res = vatapi.getVatByQuoteId(quoteId);

		if (res.success == true) {
			if (res.data.VAT != null && res.data.VAT.size() != 0) {

				String vat = res.data.VAT[0];

				SBQQ__Quote__c q = new SBQQ__Quote__c(
					Id=quoteId,
					VAT_Registration_Number__c = vat);
				Try {
					update q;
					result.updated = true;
					result.success = true;
					System.debug(LoggingLevel.DEBUG, 'CPQQuoteService.VATUpdate :: updating quote = ' + q);
				} catch(DmlException ex) {
					result.success = false;
					result.message = 'Unable to update quote with VAT# '+vat;
				}
			} else {
				result.message = 'A VAT registration number could not be found.'; 
			}
		} else {
			result.message = (res.error != null ? res.error : 'A VAT registration number could not be found.');
		}		

		System.debug(LoggingLevel.DEBUG, 'CPQQuoteService.VATUpdate :: result = ' + result);

		return result;
	}


	webService static Response TaxUpdate(Id quoteId) {
		Response result = new Response();
		result.success = false;

		TaxApi taxapi = new TaxApi();
		TaxApi.Response res = taxapi.getTaxByQuoteId(quoteId);

		result.success = res.success;
		System.debug(LoggingLevel.DEBUG, 'CPQQuoteService.TaxUpdate :: res.success = ' + res.success);
		if (res.success == false) {
			result.message = 'Unable to retrieve tax information';
		}

		try {
			if (res.quote != null) {
				System.debug(LoggingLevel.DEBUG, 'CPQQuoteService.TaxUpdate :: Updating quote = ' + res.quote);
				result.updated=true;
				update res.quote;
			}

			if (res.quoteLines != null && res.quoteLines.size() > 0) {
				System.debug(LoggingLevel.DEBUG, 'CPQQuoteService.TaxUpdate :: Updating QuoteLines = ' + res.quoteLines);
				result.updated=true;
				update res.quoteLines;
			}
		} catch (DmlException ex) {
			result.message = 'There was an error and the Tax information could not be saved: ' + ex.getMessage();
			result.updated=false;
		}

		return result;
	}

	/**
	 * Complete prerequisite actions for previewing an approval
	 * **Logic converted from the js button
	 */
	webService static Response PreApprovalActions(Id quoteId) {
		Response result = new Response();
		result.success = false;

		List<SBQQ__Quote__c> quotes = [SELECT Id, Prevent_Approval__c, Account_Compliance_DynamicMgr__c, Account_Compliance_Manager__c, End_User_Account_Id__c, Account_Hierarchy_Id__c
										FROM SBQQ__Quote__c WHERE Id = :quoteId LIMIT 1];
		if (quotes.size() > 0) {
			SBQQ__Quote__c quote = quotes[0];

			if (quote.Prevent_Approval__c == false) {

				String query = 'SELECT Id, Compliance_Manager__c FROM Compliance__c ' +
							   'WHERE Compliance_Manager__c != null AND Compliance_Manager__c != \'\' AND RecordType.DeveloperName = \'Compliance_Audit\' AND Project_Phase__c IN (\'Create\',\'Discover\',\'Evaluate\',\'Identify\',\'Negotiate\',\'Notified\') ';
				
				Id accHierarchyId = quote.Account_Hierarchy_Id__c;

				if (quote.Account_Compliance_DynamicMgr__c == true) {
                    //LDW Q2C2 1156 - throws:  An Apex error occurred: System.QueryException: Variable does not exist: quote.End_User_Account_Id__c 
					if ( quote.Account_Hierarchy_Id__c == null || quote.Account_Hierarchy_Id__c == '')
						query += 'AND Account__c = \'' + quote.End_User_Account_Id__c + '\'';
					else
						query += 'AND Account__r.InSituCah__Ultimate_Parent__c = \'' + accHierarchyId  + '\'';
					query += 'ORDER BY CreatedDate DESC LIMIT 1';

					List<Compliance__c> audits = Database.query(query);
					if (audits.size() > 0) {
						Compliance__c audit = audits[0];
						quote.Account_Compliance_Manager__c = audit.Compliance_Manager__c;

						try {
							update quote;

							result.success = true;
							return result;

						} catch (DmlException ex) {
							result.message = 'There was an error updating the quote, exception: ' + ex.getMessage();
						}
					}

				} else {
					if (quote.Account_Compliance_Manager__c != null || quote.Account_Compliance_Manager__c != '') {
						quote.Account_Compliance_Manager__c = null;

						try {
							update quote;

							result.success = true;
							return result;

						} catch (DmlException ex) {
							result.message = 'There was an error updating the quote, exception: ' + ex.getMessage();
						}
					}
				}

				// made it this far
				result.success = true;

			} else {
				result.message = 'Quote End Date has passed, cannot preview approvals.';
			}
		} else {
			result.message = 'There was an error and the quote could not be loaded';
		}

		return result;
	}


	webService static Response SubmitForProcessing(Id quoteId) {
		Response result = new Response();
		result.success = false;

        //LDW check if quote calculation is running
        system.debug('*** ldw submitForProcessing checking calculation job');
        
        string recId = quoteid + '::QuoteCalculator';
        List<sbqq__recordjob__c> rj = [select SBQQ__JobId__c from sbqq__recordjob__c where SBQQ__RecordId__c = :recId limit 1];
        
        system.debug('*** ldw submitForProcessing checking calculation job - rj: ' + rj);
        
        if (rj != null && rj.size() > 0)
        {
            List<AsyncApexJob> aj =  [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedBy.Email
                                      FROM AsyncApexJob WHERE Id = :rj[0].SBQQ__JobId__c];
            
            system.debug('*** ldw submitForProcessing checking calculation job - aj: ' + aj);
            
            if (((aj != null && aj.size() > 0) && (aj[0].status == 'Queued' || aj[0].status == 'Processing')) || test.isRunningTest())
            {
                result.success = false;
                result.message = 'Quote is still calculating, please exit and check the "Recalculating..." indicator on the quote.';
                return result;
            }
        }
        //end - check if quote calculation is running
           
		SBQQ__Quote__c q = new SBQQ__Quote__c(
			Id=quoteId,
			SBQQ__Status__c = '5 - Pending Order Creation'
		);

		Try {
			update q;
			result.updated = true;
			result.success = true;
			System.debug(LoggingLevel.DEBUG, 'CPQQuoteService.SubmitForProcessing :: updating quote = ' + q);

			CPQQuoteService.SendCloudFiles(quoteId);

		} catch(DmlException ex) {
			result.success = false;
			result.message = 'There was an error and the Tax information could not be saved: ' + ex.getMessage();
		}


		return result;
	}
    
    webService static Response SubmitQuoteDocumentForProcessing(Id quoteId, Id documentId) {
        System.debug('SubmitQuoteDocumentForProcessing quoteId ::'+quoteId + ', documentId ::'+documentId);
		Response result = new Response();
		result.success = false;

        //LDW check if quote calculation is running
        system.debug('*** ldw submitForProcessing checking calculation job');
        
        string recId = quoteid + '::QuoteCalculator';
        List<sbqq__recordjob__c> rj = [select SBQQ__JobId__c from sbqq__recordjob__c where SBQQ__RecordId__c = :recId limit 1];
        
        system.debug('*** ldw submitForProcessing checking calculation job - rj: ' + rj);
        
        if (rj != null && rj.size() > 0)
        {
            List<AsyncApexJob> aj =  [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedBy.Email
                                      FROM AsyncApexJob WHERE Id = :rj[0].SBQQ__JobId__c];
            
            system.debug('*** ldw submitForProcessing checking calculation job - aj: ' + aj);
            
            if (((aj != null && aj.size() > 0) && (aj[0].status == 'Queued' || aj[0].status == 'Processing')) || test.isRunningTest())
            {
                result.success = false;
                result.message = 'Quote is still calculating, please exit and check the "Recalculating..." indicator on the quote.';
                return result;
            }
        }
        //end - check if quote calculation is running
           
		SBQQ__Quote__c q = new SBQQ__Quote__c(
			Id=quoteId,
			SBQQ__Status__c = '5 - Pending Order Creation'
		);

		Try {
			update q;
			result.updated = true;
			result.success = true;
			System.debug(LoggingLevel.DEBUG, 'CPQQuoteService.SubmitQuoteForProcessing :: updating quote = ' + q);

			CPQQuoteService.SendCloudFiles(quoteId, documentId);

		} catch(DmlException ex) {
			result.success = false;
			result.message = 'There was an error and the Tax information could not be saved: ' + ex.getMessage();
            System.debug(LoggingLevel.DEBUG, 'Exception :: ' + ex.getMessage());
		}

		System.debug(LoggingLevel.DEBUG, 'Returning result :: ' + result);
		return result;
	}

	@future(callout=true)
	public static void SendCloudFiles(Id quoteId) {

		List<ServerUrl__c> serverUrls = [SELECT ServerUrl__c, ClientId__c FROM ServerUrl__c WHERE Name='SendCloudFiles' LIMIT 1];
		if (serverUrls.size() == 1) {
			ServerUrl__c serverUrl = serverUrls[0];

			Httprequest request = new HttpRequest();
			Http http = new Http();
			request.setMethod('PUT');
			request.setBody('blank');
			try {
                HttpResponse response;

                if (Test.isRunningTest()) {
                    response = getTestSendCloudFilesResponse();
                } else {
                    request.setEndpoint(serverUrl.ServerUrl__c + serverUrl.ClientId__c + '?docId='+quoteId);
                    response = http.send(request);
                }

                System.debug('CPQQUoteService.SendCloudFiles :: response = ' + response);

                if (response.getStatus() == 'OK' && response.getStatusCode() == 200)
                    System.debug(LoggingLevel.DEBUG, 'CPQQUoteService.SendCloudFiles :: response = OK (200)' );
                else
					System.debug(LoggingLevel.DEBUG, 'CPQQUoteService.SendCloudFiles :: response = ' + response.getStatus());


            } catch (System.CalloutException e) {
                System.debug('CPQQUoteService.SendCloudFiles :: CalloutException e = ' + e + ' Message = ' + e.getMessage());
            }

		}
	}
    
    @future(callout=true)
	public static void SendCloudFiles(Id quoteId, Id documentId) {
		System.debug('SendCloudFiles quoteId ::'+quoteId + ', documentId ::'+documentId);
		CPQ_CloudAttachment_API.uploadQuoteFileToCloud(quoteId,documentId);
	}

	public static HttpResponse getTestSendCloudFilesResponse() {
        HttpResponse response = new HttpResponse();
        response.setStatusCode(200);
        response.setStatus('OK');
        response.setBody('Completed');

        return response;
    }
}