//This class prevents multiple execution of function inside a trigger for instances
//when a trigger is activated more than once maybe for a workflow rule etc. but the functions need to run only once

global class SingleExecution{
	private static boolean blnAlreadyDone = false;

	public static boolean hasAlreadyDone(){ 
    	return blnAlreadyDone;
	}

	public static void setAlreadyDone() {
    	blnAlreadyDone = true;  	
	}

	public static void forceResetAlreadyDone() {
    	blnAlreadyDone = false; 
	}
}